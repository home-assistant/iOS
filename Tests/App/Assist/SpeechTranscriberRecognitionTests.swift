import AVFoundation
@testable import HomeAssistant
import Speech
import Testing

/// The app's transcriber, not the Speech framework's type of the same name.
@available(iOS 17.0, *)
private typealias Transcriber = HomeAssistant.SpeechTranscriber

/// What the transcriber does with the recognizer's callbacks and the permission answers, driven
/// directly since a test can neither produce recognition results nor answer the system prompts:
/// partial and final transcripts, errors and the cancellation the recognizer reports after the
/// audio ends, and the microphone level shown while listening.
@MainActor
struct SpeechTranscriberRecognitionTests {
    /// Records everything the transcriber reports through its callbacks.
    private final class Reports {
        var transcripts: [(text: String, isFinal: Bool)] = []
        var errors: [Error] = []
        var listening: [Bool] = []
    }

    @available(iOS 17.0, *)
    private func transcriber(_ reports: Reports) -> Transcriber {
        let transcriber = Transcriber(localeIdentifier: "en-US")
        transcriber.managesAudioSession = false
        transcriber.onTranscriptUpdate = { reports.transcripts.append(($0, $1)) }
        transcriber.onError = { reports.errors.append($0) }
        transcriber.onListeningStateChange = { reports.listening.append($0) }
        return transcriber
    }

    @Test func aDeniedMicrophoneStopsThePermissionRequest() async {
        guard #available(iOS 17.0, *) else { return }
        let transcriber = transcriber(Reports())
        var askedForSpeech = false
        transcriber.requestMicrophoneAccess = { false }
        transcriber.requestSpeechRecognitionAuthorization = { answer in
            askedForSpeech = true
            answer(.authorized)
        }

        let error = await #expect(throws: Transcriber.TranscriberError.self) {
            try await transcriber.requestPermission()
        }
        #expect(error?.errorDescription == Transcriber.TranscriberError.microphoneNotAuthorized.errorDescription)
        #expect(transcriber.errorMessage == "Microphone permission required")
        #expect(!askedForSpeech)
    }

    @Test func deniedSpeechRecognitionFailsThePermissionRequest() async {
        guard #available(iOS 17.0, *) else { return }
        let transcriber = transcriber(Reports())
        transcriber.requestMicrophoneAccess = { true }
        transcriber.requestSpeechRecognitionAuthorization = { $0(.denied) }

        let error = await #expect(throws: Transcriber.TranscriberError.self) {
            try await transcriber.requestPermission()
        }
        #expect(
            error?.errorDescription == Transcriber.TranscriberError.speechRecognitionNotAuthorized.errorDescription
        )
        #expect(transcriber.errorMessage == "Speech recognition permission required")
    }

    @Test func grantedPermissionsLetTheRequestThrough() async throws {
        guard #available(iOS 17.0, *) else { return }
        let transcriber = transcriber(Reports())
        transcriber.requestMicrophoneAccess = { true }
        transcriber.requestSpeechRecognitionAuthorization = { $0(.authorized) }

        try await transcriber.requestPermission()

        #expect(transcriber.errorMessage == nil)
    }

    /// A final transcript is reported once, however many final callbacks follow.
    @Test func aFinalTranscriptIsReportedOnce() {
        guard #available(iOS 17.0, *) else { return }
        let reports = Reports()
        let transcriber = transcriber(reports)

        transcriber.handleRecognition(transcript: "Turn on the lights", isFinal: true, error: nil)
        transcriber.handleRecognition(transcript: "Turn on the lights", isFinal: true, error: nil)

        #expect(transcriber.transcript == "Turn on the lights")
        #expect(reports.transcripts.map(\.text) == ["Turn on the lights"])
        #expect(reports.transcripts.map(\.isFinal) == [true])
        #expect(!transcriber.isListening)
    }

    @Test func anEmptyFinalTranscriptIsNotReported() {
        guard #available(iOS 17.0, *) else { return }
        let reports = Reports()
        let transcriber = transcriber(reports)

        transcriber.handleRecognition(transcript: "", isFinal: true, error: nil)

        #expect(reports.transcripts.isEmpty)
    }

    /// A partial transcript is passed on as it grows; once the transcriber has stopped, the silence
    /// timer that follows it doesn't finalize anything.
    @Test func partialTranscriptsArePassedOn() async throws {
        guard #available(iOS 17.0, *) else { return }
        let reports = Reports()
        let transcriber = transcriber(reports)

        transcriber.handleRecognition(transcript: "Turn", isFinal: false, error: nil)
        transcriber.handleRecognition(transcript: "Turn on", isFinal: false, error: nil)

        #expect(reports.transcripts.map(\.text) == ["Turn", "Turn on"])
        #expect(reports.transcripts.allSatisfy { !$0.isFinal })
        #expect(transcriber.transcript == "Turn on")

        // Past the silence timeout and the grace period that follows it.
        try await Task.sleep(for: .seconds(2.5))
        #expect(reports.transcripts.count == 2)
    }

    /// A recognizer error is reported and ends the session.
    @Test func aRecognizerErrorIsReported() {
        guard #available(iOS 17.0, *) else { return }
        let reports = Reports()
        let transcriber = transcriber(reports)
        let failure = NSError(domain: "SFSpeechErrorDomain", code: 1, userInfo: [
            NSLocalizedDescriptionKey: "Recognition failed",
        ])

        transcriber.handleRecognition(transcript: nil, isFinal: false, error: failure)

        #expect(reports.errors.map { ($0 as NSError).code } == [1])
        #expect(transcriber.errorMessage == "Recognition failed")
        #expect(reports.transcripts.isEmpty)
    }

    /// The cancellation the speech service reports after the audio ends is not an error: the
    /// transcript heard so far is delivered as final instead of being dropped.
    @Test(arguments: [1, 216])
    func aCancellationFinalizesTheTranscriptSoFar(_ code: Int) {
        guard #available(iOS 17.0, *) else { return }
        let reports = Reports()
        let transcriber = transcriber(reports)
        transcriber.handleRecognition(transcript: "Good night", isFinal: false, error: nil)

        transcriber.handleRecognition(
            transcript: nil,
            isFinal: false,
            error: NSError(domain: "kAFAssistantErrorDomain", code: code)
        )

        #expect(reports.errors.isEmpty)
        #expect(transcriber.errorMessage == nil)
        #expect(reports.transcripts.last?.text == "Good night")
        #expect(reports.transcripts.last?.isFinal == true)
    }

    /// The same numeric code from another domain is a real error.
    @Test func aCancellationCodeFromAnotherDomainIsAnError() {
        guard #available(iOS 17.0, *) else { return }
        let reports = Reports()
        let transcriber = transcriber(reports)

        transcriber.handleRecognition(transcript: nil, isFinal: false, error: NSError(domain: "Other", code: 216))

        #expect(reports.errors.count == 1)
    }

    private func buffer(samples: [Float]) throws -> AVAudioPCMBuffer {
        let format = try #require(AVAudioFormat(standardFormatWithSampleRate: 16000, channels: 1))
        let buffer = try #require(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count)))
        buffer.frameLength = AVAudioFrameCount(samples.count)
        let channel = try #require(buffer.floatChannelData?[0])
        for (index, sample) in samples.enumerated() {
            channel[index] = sample
        }
        return buffer
    }

    /// Silence sits at the bottom of the level window, a full-scale signal at the top, and quiet
    /// speech in between.
    @Test func theLevelFollowsTheSignalPower() throws {
        guard #available(iOS 17.0, *) else { return }
        let silence = try buffer(samples: Array(repeating: 0, count: 256))
        let loud = try buffer(samples: Array(repeating: 1, count: 256))
        // -30 dBFS RMS: halfway through the -45...-15 window.
        let quiet = try buffer(samples: Array(repeating: pow(10, -30 / 20), count: 256))

        #expect(Transcriber.normalizedLevel(of: silence) == 0)
        #expect(Transcriber.normalizedLevel(of: loud) == 1)
        let level = try #require(Transcriber.normalizedLevel(of: quiet))
        #expect(abs(level - 0.5) < 0.01)
    }

    @Test func buffersWithoutFloatSamplesHaveNoLevel() throws {
        guard #available(iOS 17.0, *) else { return }
        let empty = try buffer(samples: Array(repeating: 1, count: 16))
        empty.frameLength = 0
        #expect(Transcriber.normalizedLevel(of: empty) == nil)

        let format = try #require(AVAudioFormat(
            commonFormat: .pcmFormatInt16,
            sampleRate: 16000,
            channels: 1,
            interleaved: false
        ))
        let integers = try #require(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 16))
        integers.frameLength = 16
        #expect(Transcriber.normalizedLevel(of: integers) == nil)
    }
}
