import AVFoundation
import Foundation
import GRDB
import HAKit
import Shared

final class AssistViewModel: NSObject, ObservableObject {
    private enum Constants {
        /// The orb level rises fast so every syllable registers, and falls slower so it settles
        /// instead of flickering between words.
        static let audioLevelAttack: Double = 0.8
        static let audioLevelRelease: Double = 0.25
        /// Below 1: lifts quiet speech up the scale, so normal talking moves the orb noticeably.
        static let audioLevelCurve: Double = 0.65
    }

    @Published var chatItems: [AssistChatItem] = []
    @Published var pipelines: [Pipeline] = []
    @Published var preferredPipelineId: String = "" {
        didSet {
            if !oldValue.isEmpty, oldValue != preferredPipelineId {
                onPipelineChanged()
            }
        }
    }

    @Published var inputText = ""
    @Published var isRecording = false
    /// Normalized microphone input level (0...1) driving the voice orb while recording
    @Published var audioLevel: Double = 0
    @Published var showError = false
    @Published var focusOnInput = false
    @Published var errorMessage = ""
    @Published var configuration: AssistConfiguration

    private var server: Server
    private var audioRecorder: AudioRecorderProtocol
    private var audioPlayer: AudioPlayerProtocol
    private var assistService: AssistServiceProtocol
    private(set) var autoStartRecording: Bool

    private(set) var canSendAudioData = false
    /// Whether `pipelines` came from the server this session rather than only from the cache, which
    /// can predate an engine added to a pipeline since.
    private var hasFreshPipelines = false
    private var configObservationCancellable: AnyDatabaseCancellable?
    private var speechTranscriber: (any SpeechTranscriberProtocol)?
    private var speechSynthesizer: (any SpeechSynthesizerProtocol)?
    private var voiceInitiatedRequest = false
    /// The next streamed text opens a new assistant message, so it goes after a paragraph break.
    private var streamedMessageStartPending = false
    /// The text of the assistant message streaming now, to tell whether the final response is new.
    private var latestStreamedMessage = ""
    /// How far back through the sent requests the user has walked, newest first; nil while they are
    /// still on their own draft.
    private var requestHistoryOffset: Int?
    private var draftBeforeRequestHistory: String?
    /// Whether the run in progress has not ended yet. Streamed response audio starts before the run
    /// says whether to keep listening, and the microphone must not reopen while it still runs.
    private var awaitingRunEnd = false
    /// The response audio ended before the run did; whether to listen again is decided once it ends.
    private var playbackEndedBeforeRunEnd = false
    /// Whether the run in progress speaks its response, from the server or on device. A run that
    /// does not — replies muted, or a pipeline without text-to-speech — has nothing to wait for
    /// before listening again once it ends.
    private var runSpeaksResponse = false

    // Key for TTS mute setting (matches @AppStorage key in AssistSettingsView)
    static let ttsMuteKey = "assistMuteTTS"

    init(
        server: Server,
        preferredPipelineId: String = "",
        audioRecorder: AudioRecorderProtocol,
        audioPlayer: AudioPlayerProtocol,
        assistService: AssistServiceProtocol,
        autoStartRecording: Bool,
        speechTranscriber: (any SpeechTranscriberProtocol)? = nil,
        speechSynthesizer: (any SpeechSynthesizerProtocol)? = nil
    ) {
        self.server = server
        self.preferredPipelineId = preferredPipelineId
        self.audioRecorder = audioRecorder
        self.audioPlayer = audioPlayer
        self.assistService = assistService
        self.autoStartRecording = autoStartRecording
        self.speechTranscriber = speechTranscriber
        self.speechSynthesizer = speechSynthesizer
        self.configuration = AssistConfiguration.config
        super.init()

        self.audioRecorder.delegate = self
        self.assistService.delegate = self

        if ["last_used", "preferred"].contains(preferredPipelineId) {
            self.preferredPipelineId = ""
        }
    }

    @MainActor func initialRoutine() {
        AssistSession.shared.delegate = self
        // Each session refetches the pipelines, possibly for another server; until then they are only cached.
        hasFreshPipelines = false

        loadCachedPipelines()

        focusOnInput = !autoStartRecording

        if pipelines.isEmpty {
            fetchPipelines { [weak self] in
                Task { @MainActor in self?.startRecordingIfNeeded() }
            }
        } else {
            startRecordingIfNeeded()
            fetchPipelines()
        }
    }

    func onDisappear() {
        audioRecorder.stopRecording()
        audioPlayer.pause()
        speechSynthesizer?.stop()
    }

    @MainActor func assistWithText(expectingTTS: Bool = false) {
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        audioPlayer.pause()
        stopStreaming()
        voiceInitiatedRequest = expectingTTS
        startAwaitingRunEnd()
        // Already text, wherever it was transcribed: only the reply side of the run is left to decide.
        let stages = AssistRunStages(
            pipeline: selectedPipeline,
            listening: nil,
            speaking: expectingTTS ? speakingEngine : nil
        )
        assistService.assist(source: .text(
            input: inputText,
            pipelineId: preferredPipelineId,
            expectTTS: stages?.endsWithTextToSpeech == true
        ))
        appendToChat(.init(content: inputText, itemType: .input))
        inputText = ""
        resetRequestHistoryWalk()
    }

    /// The requests already sent, newest first, for walking back through them like a terminal's
    /// command history.
    private var sentRequests: [String] {
        chatItems.filter { $0.itemType == .input }.map(\.content).reversed()
    }

    /// Puts the previous sent request in the input, keeping the user's own draft to come back to.
    /// - Returns: whether there was an earlier request to show.
    @MainActor @discardableResult func recallPreviousRequest() -> Bool {
        let requests = sentRequests
        guard !requests.isEmpty else { return false }

        let offset: Int
        if let requestHistoryOffset {
            guard requestHistoryOffset + 1 < requests.count else { return false }
            offset = requestHistoryOffset + 1
        } else {
            draftBeforeRequestHistory = inputText
            offset = 0
        }
        requestHistoryOffset = offset
        inputText = requests[offset]
        return true
    }

    /// Walks back towards the newest request, and past it to the draft the user was writing.
    /// - Returns: whether there was anything later to show.
    @MainActor @discardableResult func recallNextRequest() -> Bool {
        guard let requestHistoryOffset else { return false }

        guard requestHistoryOffset > 0 else {
            inputText = draftBeforeRequestHistory ?? ""
            resetRequestHistoryWalk()
            return true
        }

        let offset = requestHistoryOffset - 1
        self.requestHistoryOffset = offset
        inputText = sentRequests[offset]
        return true
    }

    private func resetRequestHistoryWalk() {
        requestHistoryOffset = nil
        draftBeforeRequestHistory = nil
    }

    @MainActor func assistWithTextExpectingTTS() {
        assistWithText(expectingTTS: true)
    }

    @MainActor func assistWithAudio() {
        if configuration.enableOnDeviceSTT {
            if isRecording {
                if !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    assistWithText()
                } else {
                    stopStreaming()
                }
                return
            }
            audioPlayer.pause()
            inputText = ""
            startOnDeviceTranscription()
        } else {
            audioPlayer.pause()

            if isRecording {
                stopStreaming()
                return
            }

            // Checked before the microphone goes live: the backend would refuse the run anyway, and
            // the user would be left talking to nothing.
            guard voiceRunStages != nil else {
                Current.Log.error("Assist pipeline \(preferredPipelineId) has no speech-to-text engine")
                appendToChat(.init(content: L10n.Assist.Error.speechToTextUnsupported, itemType: .error))
                focusOnInput = true
                return
            }

            // Remove text from input to make animation look better
            inputText = ""

            audioRecorder.startRecording()
            // Wait until green light from recorder delegate 'didStartRecording'
        }
    }

    func subscribeForConfigChanges() {
        let observation = ValueObservation.tracking { db in
            try AssistConfiguration.fetchOne(db, key: AssistConfiguration.singletonID)
        }

        configObservationCancellable = observation.start(
            in: Current.database(),
            onError: { error in
                Current.Log.error("Failed to observe AssistConfiguration changes: \(error)")
            },
            onChange: { [weak self] newConfiguration in
                guard let self else { return }
                if let newConfiguration {
                    if newConfiguration.onDeviceSTTLocaleIdentifier != configuration.onDeviceSTTLocaleIdentifier {
                        speechTranscriber = nil
                    }
                    if newConfiguration.onDeviceTTSVoiceIdentifier != configuration.onDeviceTTSVoiceIdentifier {
                        speechSynthesizer = nil
                    }
                    configuration = newConfiguration
                    Current.Log.info("AssistConfiguration updated: \(newConfiguration)")
                }
            }
        )
    }

    private func startAssistAudioPipeline(audioSampleRate: Double) {
        assistService.assist(
            source: .audio(
                pipelineId: voicePipelineId,
                audioSampleRate: audioSampleRate,
                tts: voiceRunStages?.endsWithTextToSpeech == true
            )
        )
    }

    /// Voice runs fall back to the first pipeline while "Preferred" has not been resolved.
    private var voicePipelineId: String? {
        preferredPipelineId.isEmpty ? pipelines.first?.id : preferredPipelineId
    }

    /// The pipeline runs go to, once its capabilities are known to be current. Until then nil, so
    /// requests go out as the user's settings ask and `AssistService` checks them against the server.
    private var selectedPipeline: Pipeline? {
        guard hasFreshPipelines else { return nil }
        return pipelines.first { $0.id == voicePipelineId }
    }

    /// Who transcribes what the user says into the microphone.
    private var listeningEngine: AssistSpeechEngine {
        configuration.enableOnDeviceSTT ? .onDevice : .server
    }

    /// Who speaks the reply to a spoken request, or nil when replies are muted.
    private var speakingEngine: AssistSpeechEngine? {
        guard !configuration.muteTTS else { return nil }
        return configuration.enableOnDeviceTTS ? .onDevice : .server
    }

    /// The stages a request spoken into the microphone runs, or nil when the selected pipeline
    /// cannot transcribe it and the user does not transcribe on device either.
    private var voiceRunStages: AssistRunStages? {
        AssistRunStages(pipeline: selectedPipeline, listening: listeningEngine, speaking: speakingEngine)
    }

    private func replaceAssistService(server: Server) {
        assistService = AssistService(server: server)
        assistService.delegate = self
    }

    private func appendToChat(_ item: AssistChatItem) {
        if item.itemType == .output {
            /*
             Always replace last output chat item in case a new one is
             appended in sequence, avoiding duplicate content in case the pipeline supports stream responses
             */
            if [.output, .typing].contains(chatItems.last?.itemType) {
                chatItems.removeLast()
            }
        } else {
            if [.typing, .pending].contains(chatItems.last?.itemType) {
                chatItems.removeLast()
            }
        }

        chatItems.append(item)
        if item.itemType == .input {
            chatItems.append(.init(content: "", itemType: .typing))
        }
    }

    private func fetchPipelines(completion: (() -> Void)? = nil) {
        assistService.fetchPipelines { [weak self] response in
            guard let self else {
                self?.showError(message: L10n.Assist.Error.pipelinesResponse)
                return
            }
            hasFreshPipelines = response != nil

            // Fetch pipelines method already saves new values in database
            // loading cache now
            loadCachedPipelines()
            completion?()
        }
    }

    private func loadCachedPipelines() {
        do {
            if let cachedPipelineConfig = try Current.database().read({ db in
                try AssistPipelines
                    .filter(Column(DatabaseTables.AssistPipelines.serverId.rawValue) == server.identifier.rawValue)
                    .fetchOne(db)
            }) {
                if preferredPipelineId.isEmpty {
                    setPreferredPipelineId(cachedPipelineConfig.preferredPipeline)
                }
                pipelines = cachedPipelineConfig.pipelines
            } else {
                Current.Log.error("Error loading cached pipelines: No cache found.")
            }
        } catch {
            Current.Log.error("Error loading cached pipelines: \(error)")
        }
    }

    private func setPreferredPipelineId(_ pipelineId: String) {
        preferredPipelineId = pipelineId
    }

    @MainActor private func updatePendingTranscription(_ text: String) {
        if chatItems.last?.itemType == .pending {
            chatItems.removeLast()
        }
        if !text.isEmpty {
            chatItems.append(.init(content: text, itemType: .pending))
        }
    }

    @MainActor private func submitPendingTranscriptionIfNeeded() {
        guard isRecording, !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        assistWithTextExpectingTTS()
    }

    @MainActor func stopStreaming() {
        isRecording = false
        canSendAudioData = false
        audioLevel = 0

        // Stop traditional audio recording
        audioRecorder.stopRecording()
        assistService.finishSendingAudio()

        speechTranscriber?.stopListening()

        // Remove pending transcription bubble if recording stopped without submitting
        if chatItems.last?.itemType == .pending {
            chatItems.removeLast()
        }

        Current.Log.info("Stop recording audio for Assist")
    }

    // MARK: - On-Device TTS Methods

    private func speakWithOnDeviceTTS(_ text: String) {
        if speechSynthesizer == nil {
            let voiceIdentifier = configuration.onDeviceTTSVoiceIdentifier
            speechSynthesizer = voiceIdentifier.map { SpeechSynthesizer(voiceIdentifier: $0) } ?? SpeechSynthesizer()
        }

        speechSynthesizer?.onFinished = { [weak self] in
            Task { @MainActor in self?.responseAudioDidEnd() }
        }
        speechSynthesizer?.speak(text)
    }

    @MainActor private func startRecordingIfNeeded() {
        guard autoStartRecording else { return }
        Current.Log.info("Auto start recording triggered in Assist")
        autoStartRecording = false
        assistWithAudio()
    }

    private func updateAudioLevel(_ level: Float) {
        DispatchQueue.main.async { [weak self] in
            guard let self, isRecording else { return }
            let shaped = pow(Double(level), Constants.audioLevelCurve)
            let smoothing = shaped > audioLevel ? Constants.audioLevelAttack : Constants.audioLevelRelease
            audioLevel = audioLevel * (1 - smoothing) + shaped * smoothing
        }
    }

    private func showError(message: String) {
        DispatchQueue.main.async { [weak self] in
            self?.errorMessage = message
            self?.showError = true
        }
    }

    private func prefixStringToData(prefix: String, data: Data) -> Data {
        guard let prefixData = prefix.data(using: .utf8) else {
            return data
        }
        return prefixData + data
    }

    private func startAwaitingRunEnd() {
        awaitingRunEnd = true
        playbackEndedBeforeRunEnd = false
        runSpeaksResponse = false
    }

    /// Called when the response audio or the on-device voice ends, or could not play.
    @MainActor private func responseAudioDidEnd() {
        guard !awaitingRunEnd else {
            playbackEndedBeforeRunEnd = true
            return
        }
        startRecordingAgainIfNeeded()
    }

    @MainActor private func startRecordingAgainIfNeeded() {
        if assistService.shouldStartListeningAgainAfterPlaybackEnd {
            assistService.resetShouldStartListeningAgainAfterPlaybackEnd()
            assistWithAudio()
        }
    }

    private func onPipelineChanged() {
        // Find the pipeline name from the ID
        if let pipeline = pipelines.first(where: { $0.id == preferredPipelineId }) {
            appendToChat(.init(content: pipeline.name, itemType: .info))
            Current.Log.info("Pipeline changed to: \(pipeline.name) (\(preferredPipelineId))")
        }
    }

    // MARK: - On-Device Transcription Methods

    @MainActor private func startOnDeviceTranscription() {
        // Use a pre-injected transcriber (e.g. from tests) or create a production one.
        if speechTranscriber == nil {
            guard #available(iOS 17.0, *) else { return }
            let localeIdentifier = configuration.onDeviceSTTLocaleIdentifier
            speechTranscriber = localeIdentifier.map { SpeechTranscriber(localeIdentifier: $0) } ?? SpeechTranscriber()
        }

        guard let transcriber = speechTranscriber else { return }

        transcriber.onTranscriptUpdate = { [weak self] text, isFinal in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.inputText = text
                self.updatePendingTranscription(text)
                if isFinal {
                    self.assistWithTextExpectingTTS()
                }
            }
        }

        transcriber.onError = { [weak self] error in
            Task { @MainActor [weak self] in
                guard let self, self.isRecording else { return }
                self.showError(message: error.localizedDescription)
                self.stopStreaming()
            }
        }

        transcriber.onAudioLevelUpdate = { [weak self] level in
            self?.updateAudioLevel(level)
        }

        transcriber.onListeningStateChange = { [weak self] listening in
            Task { @MainActor [weak self] in
                guard let self, !listening else { return }
                self.submitPendingTranscriptionIfNeeded()
                self.isRecording = false
            }
        }

        isRecording = true

        Task { @MainActor in
            do {
                try await transcriber.startListening()
            } catch {
                self.showError(message: error.localizedDescription)
                self.isRecording = false
            }
        }
    }
}

extension AssistViewModel: AudioRecorderDelegate {
    func didFailToRecord(error: any Error) {
        showError(message: error.localizedDescription)
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            // The recorder has stopped, so no more audio will reach the run. Abandon it rather than
            // leave the server waiting for the rest.
            canSendAudioData = false
            assistService.cancelRun()
        }
    }

    func didOutputSample(data: Data) {
        guard canSendAudioData else { return }
        assistService.sendAudioData(data)
    }

    func didStartRecording(with sampleRate: Double) {
        // Queued ahead of the run's events, which also arrive on the main queue.
        DispatchQueue.main.async { [weak self] in
            self?.startAwaitingRunEnd()
            self?.isRecording = true
            self?.voiceInitiatedRequest = true
            #if DEBUG
            self?.appendToChat(.init(content: "didStartRecording(with sampleRate: \(sampleRate)", itemType: .info))
            #endif
        }
        startAssistAudioPipeline(audioSampleRate: sampleRate)
    }

    func didStopRecording() {
        DispatchQueue.main.async { [weak self] in
            self?.isRecording = false
            self?.audioLevel = 0
        }
    }

    func didUpdateAudioLevel(_ level: Float) {
        updateAudioLevel(level)
    }
}

extension AssistViewModel: AssistServiceDelegate {
    var playsStreamedResponseAudio: Bool { true }

    func didStartStreamResponseMessage() {
        streamedMessageStartPending = true
        latestStreamedMessage = ""
    }

    func didReceiveStreamResponseChunk(_ content: String) {
        // A delta without text must not turn the typing indicator into an empty bubble.
        guard !content.isEmpty else { return }
        var text = streamedOutput
        if streamedMessageStartPending {
            text = Self.joinWithParagraphBreak(text, content)
            streamedMessageStartPending = false
        } else {
            text += content
        }
        latestStreamedMessage += content
        appendToChat(.init(content: text, itemType: .output))
    }

    /// The text streamed so far in this turn, if the last chat item is the streamed output.
    private var streamedOutput: String {
        guard let lastItemInList = chatItems.last, lastItemInList.itemType == .output else { return "" }
        return lastItemInList.content
    }

    /// Joins two assistant messages with a paragraph break, as the frontend does, counting any line
    /// breaks the two texts already have at the seam.
    static func joinWithParagraphBreak(_ previous: String, _ next: String) -> String {
        guard !previous.isEmpty, !next.isEmpty else { return previous + next }
        let newlines = previous.reversed().prefix(while: \.isNewline).count + next.prefix(while: \.isNewline).count
        return previous + String(repeating: "\n", count: max(0, 2 - newlines)) + next
    }

    func didReceiveEvent(_ event: AssistEvent) {
        if [.sttEnd, .runEnd].contains(event), isRecording {
            Task { @MainActor in self.stopStreaming() }
        }
        if event == .runEnd {
            awaitingRunEnd = false
            // A question back to a spoken request is answered once the run is over and its response
            // has been heard, or straight away when nothing is spoken. A typed request is answered by
            // typing, so it never opens the microphone.
            if voiceInitiatedRequest, !runSpeaksResponse || playbackEndedBeforeRunEnd {
                playbackEndedBeforeRunEnd = false
                Task { @MainActor in self.startRecordingAgainIfNeeded() }
            }
        }
    }

    func didReceiveSttContent(_ content: String) {
        appendToChat(.init(content: content, itemType: .input))
    }

    func didReceiveIntentEndContent(_ content: String) {
        // The response holds only the final assistant message, so it is merged into the streamed
        // text instead of replacing it: otherwise the text written before a tool call is lost.
        let streamed = streamedOutput
        let text: String
        if streamed.isEmpty {
            text = content
        } else if latestStreamedMessage.trimmingCharacters(in: .whitespacesAndNewlines) ==
            content.trimmingCharacters(in: .whitespacesAndNewlines) {
            text = streamed
        } else {
            text = Self.joinWithParagraphBreak(streamed, content)
        }
        streamedMessageStartPending = false
        latestStreamedMessage = ""
        appendToChat(.init(content: text, itemType: .output))
        if configuration.enableOnDeviceTTS, !configuration.muteTTS, voiceInitiatedRequest {
            runSpeaksResponse = true
            speakWithOnDeviceTTS(content)
        }
    }

    func didReceiveGreenLightForAudioInput() {
        canSendAudioData = true
    }

    func didReceiveTtsMediaUrl(_ mediaUrl: URL) {
        runSpeaksResponse = true
        if configuration.muteTTS {
            Current.Log.info("TTS is muted by user setting, skipping audio playback")
            // Check if we should continue the conversation (e.g., for follow-up questions)
            Task { @MainActor in self.responseAudioDidEnd() }
            return
        }

        audioPlayer.delegate = self
        audioPlayer.play(url: mediaUrl, server: server)
    }

    func didReceiveError(code: String, message: String) {
        Current.Log.error("Assist error: \(code)")
        // A failed run never ends, so audio that ends after it cannot reopen the microphone for a
        // question an earlier turn asked.
        playbackEndedBeforeRunEnd = false
        appendToChat(.init(content: message, itemType: .error))
        // Recording starts before the pipeline is subscribed, so a run that fails on the way up —
        // a rejected `assist_pipeline/run`, for instance — arrives with the microphone still live.
        // Leaving it there keeps the view in its listening state with nothing left to send to.
        Task { @MainActor [weak self] in
            guard let self, isRecording else { return }
            stopStreaming()
        }
    }
}

extension AssistViewModel: AssistSessionDelegate {
    func didRequestNewSession(_ context: AssistSessionContext) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            if context.server != server {
                server = context.server
                replaceAssistService(server: context.server)
            }
            preferredPipelineId = context.pipelineId
            autoStartRecording = context.autoStartRecording
            initialRoutine()
        }
    }
}

extension AssistViewModel: AudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AudioPlayer) {
        Task { @MainActor in responseAudioDidEnd() }
    }

    func volumeIsZero() {
        Task { @MainActor in responseAudioDidEnd() }
    }
}
