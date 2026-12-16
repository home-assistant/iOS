import GRDB
@testable import HomeAssistant
@testable import Shared
import XCTest

/// The Assist screen's model against a database of the test's own: pipelines and settings read from
/// and observed in it, a new session for another server, the pipeline picker, muted replies, and
/// the microphone level and audio while listening.
final class AssistViewModelSessionTests: XCTestCase {
    private var previousDatabase: (() -> DatabaseQueue)!
    private var database: DatabaseQueue!
    private var recorder: MockAudioRecorder!
    private var player: MockAudioPlayer!
    private var service: MockAssistService!

    override func setUpWithError() throws {
        try super.setUpWithError()
        previousDatabase = Current.database
        let database = try DatabaseQueue()
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }
        self.database = database
        Current.database = { database }
        recorder = MockAudioRecorder()
        player = MockAudioPlayer()
        service = MockAssistService()
        AssistSession.shared.delegate = nil
    }

    override func tearDown() {
        AssistSession.shared.delegate = nil
        Current.database = previousDatabase
        database = nil
        recorder = nil
        player = nil
        service = nil
        ServerFixture.reset()
        super.tearDown()
    }

    private func makeSut(
        preferredPipelineId: String = "",
        speechTranscriber: (any SpeechTranscriberProtocol)? = nil
    ) -> AssistViewModel {
        AssistViewModel(
            server: ServerFixture.standard,
            preferredPipelineId: preferredPipelineId,
            audioRecorder: recorder,
            audioPlayer: player,
            assistService: service,
            autoStartRecording: false,
            speechTranscriber: speechTranscriber
        )
    }

    private func pipeline(_ id: String, _ name: String) -> Pipeline {
        Pipeline(id: id, language: "en", name: name, sttEngine: "stt.cloud", ttsEngine: "tts.cloud")
    }

    /// The placeholder ids the frontend sends stand for "no preference".
    func testPlaceholderPipelineIdsMeanNoPreference() {
        XCTAssertEqual(makeSut(preferredPipelineId: "last_used").preferredPipelineId, "")
        XCTAssertEqual(makeSut(preferredPipelineId: "preferred").preferredPipelineId, "")
        XCTAssertEqual(makeSut(preferredPipelineId: "kitchen").preferredPipelineId, "kitchen")
    }

    /// Cached pipelines are shown right away, with the server's preferred one selected.
    @MainActor
    func testCachedPipelinesAreLoadedWithThePreferredOne() throws {
        try database.write { db in
            try AssistPipelines(
                serverId: ServerFixture.standard.identifier.rawValue,
                preferredPipeline: "kitchen",
                pipelines: [pipeline("living", "Living room"), pipeline("kitchen", "Kitchen")]
            ).insert(db)
        }
        service.holdsPipelinesCompletion = true
        let sut = makeSut()

        sut.initialRoutine()

        XCTAssertEqual(sut.pipelines.map(\.id), ["living", "kitchen"])
        XCTAssertEqual(sut.preferredPipelineId, "kitchen")
        XCTAssertTrue(service.fetchPipelinesCalled)
        service.completePendingPipelinesFetch()
    }

    /// Picking another pipeline announces it in the conversation.
    @MainActor
    func testChangingThePipelineAnnouncesIt() {
        let sut = makeSut(preferredPipelineId: "living")
        sut.pipelines = [pipeline("living", "Living room"), pipeline("kitchen", "Kitchen")]

        sut.preferredPipelineId = "kitchen"

        XCTAssertEqual(sut.chatItems.last?.content, "Kitchen")
        XCTAssertEqual(sut.chatItems.last?.itemType, .info)

        // An id that isn't listed announces nothing.
        sut.preferredPipelineId = "unknown"
        XCTAssertEqual(sut.chatItems.count, 1)
    }

    /// Settings saved elsewhere reach an open Assist screen.
    @MainActor
    func testSavedSettingsReachTheScreen() {
        let sut = makeSut()
        sut.subscribeForConfigChanges()
        XCTAssertFalse(sut.configuration.muteTTS)

        AssistConfiguration(
            enableOnDeviceSTT: true,
            onDeviceSTTLocaleIdentifier: "pt-BR",
            muteTTS: true,
            enableOnDeviceTTS: true,
            onDeviceTTSVoiceIdentifier: "voice"
        ).save()

        let updated = expectation(for: NSPredicate { _, _ in
            sut.configuration.onDeviceSTTLocaleIdentifier == "pt-BR"
        }, evaluatedWith: nil)
        wait(for: [updated], timeout: 30)
        XCTAssertTrue(sut.configuration.muteTTS)
        XCTAssertEqual(sut.configuration.onDeviceTTSVoiceIdentifier, "voice")
        XCTAssertEqual(AssistConfiguration.config, sut.configuration)
    }

    /// With replies muted, the audio isn't played, but a continued conversation still resumes.
    @MainActor
    func testAMutedReplyIsNotPlayed() throws {
        let sut = makeSut()
        sut.configuration.muteTTS = true
        service.shouldStartListeningAgainAfterPlaybackEnd = true

        try sut.didReceiveTtsMediaUrl(XCTUnwrap(URL(string: "http://127.0.0.1:9/tts.mp3")))

        XCTAssertFalse(player.playCalled)
        let resumed = expectation(for: NSPredicate { _, _ in
            self.service.resetShouldStartListeningAgainAfterPlaybackEndCalled
        }, evaluatedWith: nil)
        wait(for: [resumed], timeout: 30)
    }

    /// A session for another server replaces the Assist service and starts over with its pipeline.
    @MainActor
    func testANewSessionForAnotherServerReplacesTheService() {
        let sut = makeSut()
        let other = Server(identifier: "other", getter: { ServerFixture.standard.info }, setter: { _ in true })

        sut.didRequestNewSession(.init(server: other, pipelineId: "garage", autoStartRecording: false))

        let restarted = expectation(for: NSPredicate { _, _ in
            sut.preferredPipelineId == "garage"
        }, evaluatedWith: nil)
        wait(for: [restarted], timeout: 30)
        // The pipelines were fetched through the new service, not the one the screen started with.
        XCTAssertFalse(service.fetchPipelinesCalled)
        XCTAssertTrue(AssistSession.shared.delegate === sut)
    }

    /// While recording, the microphone level moves the orb and the audio goes to the run once the
    /// pipeline is ready for it.
    @MainActor
    func testRecordingPassesTheLevelAndTheAudioOn() {
        let sut = makeSut()
        sut.isRecording = true

        sut.didUpdateAudioLevel(1)
        let moved = expectation(for: NSPredicate { _, _ in sut.audioLevel > 0 }, evaluatedWith: nil)
        wait(for: [moved], timeout: 30)

        sut.didOutputSample(data: Data([1, 2]))
        XCTAssertFalse(service.sendAudioDataCalled)
        sut.didReceiveGreenLightForAudioInput()
        sut.didOutputSample(data: Data([3, 4]))
        XCTAssertEqual(service.audioChunksSent, [Data([3, 4])])
    }

    /// On-device transcription: the level is passed on, a growing transcript replaces its pending
    /// bubble, and tapping again with nothing heard stops listening.
    @MainActor
    func testOnDeviceTranscriptionUpdatesTheScreen() async {
        let transcriber = MockSpeechTranscriber()
        let sut = makeSut(speechTranscriber: transcriber)
        sut.configuration.enableOnDeviceSTT = true

        sut.assistWithAudio()
        XCTAssertTrue(sut.isRecording)

        transcriber.onAudioLevelUpdate?(1)
        let moved = expectation(for: NSPredicate { _, _ in sut.audioLevel > 0 }, evaluatedWith: nil)
        await fulfillment(of: [moved], timeout: 30)

        transcriber.simulateTranscriptUpdate("Turn", isFinal: false)
        transcriber.simulateTranscriptUpdate("Turn on", isFinal: false)
        let transcribed = expectation(for: NSPredicate { _, _ in sut.inputText == "Turn on" }, evaluatedWith: nil)
        await fulfillment(of: [transcribed], timeout: 30)
        XCTAssertEqual(sut.chatItems.filter { $0.itemType == .pending }.map(\.content), ["Turn on"])

        sut.inputText = ""
        sut.assistWithAudio()
        XCTAssertTrue(transcriber.stopListeningCalled)
        XCTAssertFalse(sut.isRecording)
        XCTAssertTrue(sut.chatItems.filter { $0.itemType == .pending }.isEmpty)
    }
}
