import AVFoundation
@testable import HomeAssistant
import SharedTesting
import Speech
import Testing

/// The app's transcriber, not the Speech framework's type of the same name.
@available(iOS 17.0, *)
private typealias Transcriber = HomeAssistant.SpeechTranscriber

/// A listening session end to end, with the microphone replaced by an engine in manual rendering
/// mode that the test feeds: starting reports listening, the audio reaches the level meter, and
/// stopping reports it and stops the engine.
///
/// Whether the simulator can recognize speech on device decides how far a start gets, so a
/// recognizer without on-device support is expected to refuse the start instead.
@MainActor
struct SpeechTranscriberSessionTests {
    private static let format = AVAudioFormat(standardFormatWithSampleRate: 16000, channels: 1)!

    /// Records everything the transcriber reports through its callbacks.
    private final class Reports {
        var transcripts: [(text: String, isFinal: Bool)] = []
        var listening: [Bool] = []
        var levels: [Float] = []
    }

    /// An engine that renders on demand from a constant full-scale input, with the input routed to
    /// the output so rendering pulls audio through the transcriber's tap.
    private func makeEngine() throws -> AVAudioEngine {
        let engine = AVAudioEngine()
        try engine.enableManualRenderingMode(.offline, format: Self.format, maximumFrameCount: 1024)
        let input = try #require(AVAudioPCMBuffer(pcmFormat: Self.format, frameCapacity: 1024))
        input.frameLength = 1024
        let samples = try #require(input.floatChannelData?[0])
        for index in 0 ..< 1024 {
            samples[index] = index.isMultiple(of: 2) ? 1 : -1
        }
        let accepted = engine.inputNode.setManualRenderingInputPCMFormat(Self.format) { _ in
            input.audioBufferList
        }
        try #require(accepted)
        engine.connect(engine.inputNode, to: engine.mainMixerNode, format: Self.format)
        return engine
    }

    @available(iOS 17.0, *)
    private func transcriber(
        _ reports: Reports,
        engine: AVAudioEngine,
        managesAudioSession: Bool
    ) -> Transcriber {
        let transcriber = Transcriber(localeIdentifier: "en-US")
        transcriber.managesAudioSession = managesAudioSession
        transcriber.requestMicrophoneAccess = { true }
        transcriber.requestSpeechRecognitionAuthorization = { $0(.authorized) }
        transcriber.makeAudioEngine = { engine }
        transcriber.onTranscriptUpdate = { reports.transcripts.append(($0, $1)) }
        transcriber.onListeningStateChange = { reports.listening.append($0) }
        transcriber.onAudioLevelUpdate = { reports.levels.append($0) }
        return transcriber
    }

    private var recognizesOnDevice: Bool {
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US")) else { return false }
        return recognizer.isAvailable && recognizer.supportsOnDeviceRecognition
    }

    /// With `managesAudioSession`, the transcriber also sets the shared audio session up for
    /// recording and releases it afterwards. `.sharedState`: that session is process-wide.
    @Test(.sharedState, arguments: [false, true])
    func aSessionListensMetersAndStops(managesAudioSession: Bool) async throws {
        guard #available(iOS 17.0, *) else { return }
        let engine = try makeEngine()
        let reports = Reports()
        let transcriber = transcriber(reports, engine: engine, managesAudioSession: managesAudioSession)
        guard recognizesOnDevice else {
            await #expect(throws: Transcriber.TranscriberError.self) {
                try await transcriber.startListening()
            }
            #expect(!transcriber.isListening)
            return
        }

        try await transcriber.startListening()

        // Nothing has hopped through the main actor since the start, so the session is still up
        // whatever the recognizer does next.
        #expect(transcriber.isListening)
        #expect(reports.listening == [true])
        let output = try #require(AVAudioPCMBuffer(
            pcmFormat: engine.manualRenderingFormat,
            frameCapacity: engine.manualRenderingMaximumFrameCount
        ))
        for _ in 0 ..< 8 {
            let status = try engine.renderOffline(1024, to: output)
            #expect(status == .success)
        }

        await #expect(LoadTolerantDeadline.waitUntil { !reports.levels.isEmpty })
        #expect(reports.levels.first == 1)

        transcriber.stopListening()
        #expect(!transcriber.isListening)
        #expect(reports.listening.last == false)
        #expect(!engine.isRunning)
    }

    /// A microphone that can't be used reports an empty format, which would crash the tap.
    @Test func aMissingMicrophoneFailsTheStart() async throws {
        guard #available(iOS 17.0, *) else { return }
        guard SFSpeechRecognizer(locale: Locale(identifier: "en-US"))?.isAvailable == true else { return }
        let reports = Reports()
        let transcriber = try transcriber(reports, engine: makeEngine(), managesAudioSession: false)
        transcriber.microphoneFormat = { _ in AVAudioFormat() }

        let error = await #expect(throws: Transcriber.TranscriberError.self) {
            try await transcriber.startListening()
        }

        #expect(error?.errorDescription == Transcriber.TranscriberError.audioEngineError.errorDescription)
        #expect(!transcriber.isListening)
        #expect(reports.listening == [true, false])
    }
}
