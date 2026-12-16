@testable import HomeAssistant
@testable import Shared
import XCTest

/// When the pipeline answers a spoken request with a question, Assist listens again for the answer,
/// but only once the response has been heard: after its audio ends, streamed or not, after the
/// on-device voice finishes, or straight away when nothing is spoken because replies are muted or
/// the pipeline has no text-to-speech.
final class AssistViewModelContinueConversationTests: XCTestCase {
    private var sut: AssistViewModel!
    private var recorder: MockAudioRecorder!
    private var player: MockAudioPlayer!
    private var service: MockAssistService!
    private var synthesizer: MockSpeechSynthesizer!

    private let question = "Should I remind you to bring a jacket on Saturday?"
    private let audioURL = URL(string: "https://example.com/api/tts_proxy/stream.mp3")!

    override func setUp() async throws {
        recorder = MockAudioRecorder()
        player = MockAudioPlayer()
        service = MockAssistService()
        synthesizer = MockSpeechSynthesizer()
        sut = AssistViewModel(
            server: ServerFixture.standard,
            audioRecorder: recorder,
            audioPlayer: player,
            assistService: service,
            autoStartRecording: false,
            speechSynthesizer: synthesizer
        )
        sut.configuration.muteTTS = false
        sut.configuration.enableOnDeviceTTS = false
        sut.configuration.enableOnDeviceSTT = false
    }

    @MainActor
    func testStreamedAudioIsHeardBeforeListeningAgain() async {
        await startVoiceRun()
        sut.didReceiveTtsMediaUrl(audioURL)
        await receiveQuestionAndRunEnd()
        XCTAssertTrue(player.playCalled)
        XCTAssertFalse(recorder.startRecordingCalled, "listened while the question was still being spoken")

        sut.audioPlayerDidFinishPlaying(AudioPlayer())
        await settle()

        XCTAssertTrue(recorder.startRecordingCalled)
        XCTAssertTrue(service.resetShouldStartListeningAgainAfterPlaybackEndCalled)
    }

    @MainActor
    func testAudioDeliveredAtTtsEndIsHeardBeforeListeningAgain() async {
        await startVoiceRun()
        service.shouldStartListeningAgainAfterPlaybackEnd = true
        sut.didReceiveIntentEndContent(question)
        sut.didReceiveTtsMediaUrl(audioURL)
        sut.didReceiveEvent(.runEnd)
        await settle()
        XCTAssertFalse(recorder.startRecordingCalled)

        sut.audioPlayerDidFinishPlaying(AudioPlayer())
        await settle()

        XCTAssertTrue(recorder.startRecordingCalled)
    }

    @MainActor
    func testStreamedAudioEndingBeforeTheQuestionArrivesListensOnceItDoes() async {
        await startVoiceRun()
        sut.didReceiveTtsMediaUrl(audioURL)
        sut.audioPlayerDidFinishPlaying(AudioPlayer())
        await settle()
        XCTAssertFalse(recorder.startRecordingCalled)

        await receiveQuestionAndRunEnd()

        XCTAssertTrue(recorder.startRecordingCalled)
    }

    @MainActor
    func testSilentOutputListensOnceTheQuestionArrives() async {
        await startVoiceRun()
        sut.didReceiveTtsMediaUrl(audioURL)
        sut.volumeIsZero()
        await settle()
        XCTAssertFalse(recorder.startRecordingCalled)

        await receiveQuestionAndRunEnd()

        XCTAssertTrue(recorder.startRecordingCalled)
    }

    /// Muted replies are not requested from the server at all, so no audio ever comes to wait for.
    @MainActor
    func testMutedRepliesListenAsSoonAsTheRunEnds() async {
        sut.configuration.muteTTS = true
        await startVoiceRun()
        service.shouldStartListeningAgainAfterPlaybackEnd = true
        sut.didReceiveIntentEndContent(question)
        await settle()
        XCTAssertFalse(recorder.startRecordingCalled)

        sut.didReceiveEvent(.runEnd)
        await settle()

        XCTAssertTrue(recorder.startRecordingCalled)
        XCTAssertFalse(player.playCalled)
    }

    @MainActor
    func testMutedReplyTheServerSpeaksAnywayIsNotPlayedAndListensAgain() async {
        sut.configuration.muteTTS = true
        await startVoiceRun()
        sut.didReceiveTtsMediaUrl(audioURL)
        await receiveQuestionAndRunEnd()

        XCTAssertFalse(player.playCalled)
        XCTAssertTrue(recorder.startRecordingCalled)
    }

    @MainActor
    func testPipelineWithoutTextToSpeechListensAsSoonAsTheRunEnds() async {
        await startVoiceRun()
        await receiveQuestionAndRunEnd()

        XCTAssertTrue(recorder.startRecordingCalled)
    }

    @MainActor
    func testOnDeviceVoiceIsHeardBeforeListeningAgain() async {
        sut.configuration.enableOnDeviceTTS = true
        await startVoiceRun()
        await receiveQuestionAndRunEnd()
        XCTAssertEqual(synthesizer.lastSpokenText, question)
        XCTAssertFalse(recorder.startRecordingCalled)

        synthesizer.simulateFinished()
        await settle()

        XCTAssertTrue(recorder.startRecordingCalled)
    }

    @MainActor
    func testAnswerThatIsNotAQuestionDoesNotListenAgain() async {
        await startVoiceRun()
        sut.didReceiveTtsMediaUrl(audioURL)
        sut.didReceiveIntentEndContent("It is sunny.")
        sut.didReceiveEvent(.runEnd)
        sut.audioPlayerDidFinishPlaying(AudioPlayer())
        await settle()

        XCTAssertFalse(recorder.startRecordingCalled)
    }

    @MainActor
    func testQuestionBackToATypedRequestDoesNotOpenTheMicrophone() async {
        sut.inputText = "What's the weather like this weekend?"
        sut.assistWithText()
        await receiveQuestionAndRunEnd()

        XCTAssertFalse(recorder.startRecordingCalled)
    }

    @MainActor
    func testANewVoiceRunWaitsForItsOwnAudio() async {
        await startVoiceRun()
        sut.didReceiveTtsMediaUrl(audioURL)
        sut.audioPlayerDidFinishPlaying(AudioPlayer())
        await receiveQuestionAndRunEnd()
        XCTAssertTrue(recorder.startRecordingCalled)

        // The answer starts a run of its own, whose question is spoken again before listening.
        await startVoiceRun()
        sut.didReceiveTtsMediaUrl(audioURL)
        await receiveQuestionAndRunEnd()

        XCTAssertFalse(recorder.startRecordingCalled)
    }

    // MARK: - Helpers

    /// The microphone goes live and the request is heard; the run's state is reset on the main queue.
    @MainActor
    private func startVoiceRun() async {
        sut.didStartRecording(with: 16000)
        await settle()
        // Speech-to-text ends before any response, which stops the recording.
        sut.didReceiveEvent(.sttEnd)
        await settle()
        recorder.startRecordingCalled = false
        service.resetShouldStartListeningAgainAfterPlaybackEndCalled = false
        service.shouldStartListeningAgainAfterPlaybackEnd = false
    }

    /// `AssistService` raises the flag before telling the delegate about the response.
    @MainActor
    private func receiveQuestionAndRunEnd() async {
        service.shouldStartListeningAgainAfterPlaybackEnd = true
        sut.didReceiveIntentEndContent(question)
        sut.didReceiveEvent(.ttsEnd)
        sut.didReceiveEvent(.runEnd)
        await settle()
    }

    @MainActor
    private func settle() async {
        for _ in 0 ..< 5 {
            await withCheckedContinuation { continuation in
                DispatchQueue.main.async { continuation.resume() }
            }
            await Task.yield()
        }
    }
}
