@testable import Shared
import Testing

/// The watch listens for the answer to a question back once the response has been heard, or right
/// away when nothing is spoken, and never after a written prompt.
struct WatchAssistFollowUpTests {
    private final class Listener {
        var count = 0
    }

    private func makeFollowUp(_ listener: Listener) -> WatchAssistFollowUp {
        let followUp = WatchAssistFollowUp()
        followUp.onListenAgain = { listener.count += 1 }
        return followUp
    }

    @Test func listensOnceTheSpokenQuestionEnds() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(byVoice: true)
        followUp.speechStarted()

        followUp.phoneAskedToListenAgain(afterSpeech: true)
        #expect(listener.count == 0)

        followUp.speechEnded()
        #expect(listener.count == 1)

        // Speech ending again, for another reason, does not start a second recording.
        followUp.speechEnded()
        #expect(listener.count == 1)
    }

    @Test func listensRightAwayWhenTheQuestionWasAlreadyHeard() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(byVoice: true)
        followUp.speechStarted()
        followUp.speechEnded()

        followUp.phoneAskedToListenAgain(afterSpeech: true)

        #expect(listener.count == 1)
    }

    @Test func listensRightAwayWhenNothingIsSpoken() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(byVoice: true)

        followUp.phoneAskedToListenAgain(afterSpeech: false)

        #expect(listener.count == 1)
    }

    @Test func aWrittenPromptNeverOpensTheMicrophone() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(byVoice: false)
        followUp.speechStarted()

        followUp.phoneAskedToListenAgain(afterSpeech: true)
        followUp.speechEnded()
        followUp.phoneAskedToListenAgain(afterSpeech: false)

        #expect(listener.count == 0)
    }

    @Test func aCancelledRequestIsNotAnswered() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(byVoice: true)
        followUp.speechStarted()
        followUp.phoneAskedToListenAgain(afterSpeech: true)

        followUp.cancel()
        followUp.speechEnded()
        followUp.phoneAskedToListenAgain(afterSpeech: false)

        #expect(listener.count == 0)
    }

    @Test func theAnswerWaitsForItsOwnRequestToStart() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(byVoice: true)
        followUp.phoneAskedToListenAgain(afterSpeech: false)
        #expect(listener.count == 1)

        // A late repeat of the question does not open the microphone a second time.
        followUp.phoneAskedToListenAgain(afterSpeech: false)
        #expect(listener.count == 1)

        followUp.requestStarted(byVoice: true)
        followUp.speechStarted()
        followUp.phoneAskedToListenAgain(afterSpeech: true)
        #expect(listener.count == 1)
        followUp.speechEnded()
        #expect(listener.count == 2)
    }

    @Test func aNewRequestForgetsThePreviousSpeech() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(byVoice: true)
        followUp.speechStarted()
        followUp.phoneAskedToListenAgain(afterSpeech: true)

        followUp.requestStarted(byVoice: true)
        followUp.speechEnded()

        #expect(listener.count == 0)
    }
}
