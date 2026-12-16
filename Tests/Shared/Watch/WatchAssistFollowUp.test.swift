@testable import Shared
import Testing

/// The watch follows each request to the end of its run, and listens for the answer to a question
/// back once the response has been heard, or right away when nothing is spoken, never after a
/// written prompt and never for another request.
struct WatchAssistFollowUpTests {
    private final class Listener {
        var count = 0
    }

    private func makeFollowUp(_ listener: Listener) -> WatchAssistFollowUp {
        let followUp = WatchAssistFollowUp()
        followUp.onListenAgain = { listener.count += 1 }
        return followUp
    }

    private func runEnd(
        _ requestId: String? = "stream",
        listensAgain: Bool = true,
        afterSpeech: Bool
    ) -> AssistRunEndPayload {
        AssistRunEndPayload(requestId: requestId, listensAgain: listensAgain, afterSpeech: afterSpeech)
    }

    @Test func listensOnceTheSpokenQuestionEnds() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(requestId: "stream", phoneReportsRunEnd: true)
        followUp.speechStarted()

        followUp.runEnded(runEnd(afterSpeech: true))
        #expect(listener.count == 0)
        #expect(!followUp.needsPhone)

        followUp.speechEnded()
        #expect(listener.count == 1)

        // Speech ending again, for another reason, does not start a second recording.
        followUp.speechEnded()
        #expect(listener.count == 1)
    }

    @Test func listensRightAwayWhenTheQuestionWasAlreadyHeard() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(requestId: "stream", phoneReportsRunEnd: true)
        followUp.speechStarted()
        followUp.speechEnded()

        followUp.runEnded(runEnd(afterSpeech: true))

        #expect(listener.count == 1)
    }

    /// The speech message can arrive after the end of the run, when it reached the watch with a
    /// `pong`: the watch keeps asking the iPhone until it has it, and listens once it was heard.
    @Test func waitsForSpeechThatHasNotStartedYet() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(requestId: "stream", phoneReportsRunEnd: true)

        followUp.runEnded(runEnd(afterSpeech: true))
        #expect(listener.count == 0)
        #expect(followUp.needsPhone)

        followUp.speechStarted()
        #expect(!followUp.needsPhone)
        #expect(listener.count == 0)

        followUp.speechEnded()
        #expect(listener.count == 1)
    }

    @Test func listensRightAwayWhenNothingIsSpoken() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(requestId: "stream", phoneReportsRunEnd: true)
        #expect(followUp.needsPhone)

        followUp.runEnded(runEnd(afterSpeech: false))

        #expect(listener.count == 1)
        #expect(!followUp.needsPhone)
    }

    @Test func anAnswerThatIsNotAQuestionEndsTheRequest() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(requestId: "stream", phoneReportsRunEnd: true)

        followUp.runEnded(runEnd(listensAgain: false, afterSpeech: true))
        followUp.speechStarted()
        followUp.speechEnded()

        #expect(listener.count == 0)
        #expect(!followUp.needsPhone)
    }

    @Test func aWrittenPromptNeverOpensTheMicrophone() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(requestId: nil, phoneReportsRunEnd: true)

        followUp.runEnded(runEnd(nil, afterSpeech: false))

        #expect(listener.count == 0)
        #expect(!followUp.needsPhone)
    }

    /// A late run end of an earlier request must not open the microphone while the user's answer is
    /// still waiting for its own response.
    @Test func theRunEndOfAnotherRequestIsIgnored() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(requestId: "answer", phoneReportsRunEnd: true)

        followUp.runEnded(runEnd("question", afterSpeech: false))

        #expect(listener.count == 0)
        #expect(followUp.needsPhone)
    }

    @Test func aRunEndArrivingTwiceListensOnce() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(requestId: "stream", phoneReportsRunEnd: true)

        followUp.runEnded(runEnd(afterSpeech: false))
        followUp.runEnded(runEnd(afterSpeech: false))

        #expect(listener.count == 1)
    }

    @Test func anOlderPhoneIsNotWaitedFor() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(requestId: "stream", phoneReportsRunEnd: false)

        #expect(!followUp.needsPhone)
        followUp.runEnded(runEnd(afterSpeech: false))
        #expect(listener.count == 0)
    }

    @Test func aCancelledRequestIsNotAnswered() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(requestId: "stream", phoneReportsRunEnd: true)
        followUp.speechStarted()
        followUp.runEnded(runEnd(afterSpeech: true))

        followUp.cancel()
        followUp.speechEnded()
        followUp.runEnded(runEnd(afterSpeech: false))

        #expect(listener.count == 0)
        #expect(!followUp.needsPhone)
    }

    @Test func aNewRequestForgetsThePreviousOne() {
        let listener = Listener()
        let followUp = makeFollowUp(listener)
        followUp.requestStarted(requestId: "question", phoneReportsRunEnd: true)
        followUp.speechStarted()
        followUp.speechEnded()

        followUp.requestStarted(requestId: "answer", phoneReportsRunEnd: true)
        followUp.runEnded(runEnd("answer", afterSpeech: true))

        #expect(listener.count == 0)
        #expect(followUp.needsPhone)
    }
}
