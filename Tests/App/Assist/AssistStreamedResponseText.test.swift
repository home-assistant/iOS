@testable import Shared
import Testing

struct AssistStreamedResponseTextTests {
    @Test func chunksOfOneMessageAreJoinedAsTheyCome() {
        var response = AssistStreamedResponseText()
        response.startMessage()
        response.append("It is ")
        response.append("")
        response.append("sunny.")

        #expect(response.text == "It is sunny.")
    }

    @Test func aNewMessageStartsAfterAParagraphBreak() {
        var response = AssistStreamedResponseText()
        response.startMessage()
        response.append("Let me check.")
        response.startMessage()
        response.append("It is sunny.")

        #expect(response.text == "Let me check.\n\nIt is sunny.")
    }

    @Test func aMessageThatOpensEmptyDoesNotBreakBeforeItsText() {
        var response = AssistStreamedResponseText()
        response.startMessage()
        response.append("")
        response.append("Hello")

        #expect(response.text == "Hello")
    }

    @Test func theFinalResponseAloneWhenNothingWasStreamed() {
        #expect(AssistStreamedResponseText().merged(withFinalResponse: "It is sunny.") == "It is sunny.")
    }

    @Test func theFinalResponseIsNotRepeatedWhenItWasStreamedLast() {
        var response = AssistStreamedResponseText()
        response.startMessage()
        response.append("Let me check.")
        response.startMessage()
        response.append("It is sunny. ")

        #expect(response.merged(withFinalResponse: "It is sunny.") == "Let me check.\n\nIt is sunny. ")
    }

    @Test func aFinalResponseThatWasNotStreamedFollowsTheStreamedText() {
        var response = AssistStreamedResponseText()
        response.startMessage()
        response.append("Let me check.")

        #expect(response.merged(withFinalResponse: "It is sunny.") == "Let me check.\n\nIt is sunny.")
    }

    @Test(arguments: [
        ("One\n", "Two", "One\n\nTwo"),
        ("One\n\n", "Two", "One\n\nTwo"),
        ("One", "\nTwo", "One\n\nTwo"),
        ("", "Two", "Two"),
        ("One", "", "One"),
    ])
    func paragraphBreaksCountTheLineBreaksAlreadyAtTheSeam(previous: String, next: String, joined: String) {
        #expect(AssistStreamedResponseText.joinWithParagraphBreak(previous, next) == joined)
    }
}
