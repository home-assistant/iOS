@testable import Shared
import Testing

struct AssistContinueConversationPayloadTests {
    @Test(arguments: [true, false])
    func roundTripsThroughItsWireContent(afterSpeech: Bool) {
        let payload = AssistContinueConversationPayload(afterSpeech: afterSpeech)

        #expect(AssistContinueConversationPayload(content: payload.content) == payload)
        #expect(payload.content["afterSpeech"] as? Bool == afterSpeech)
    }

    @Test func contentWithoutTheFlagIsUnreadable() {
        #expect(AssistContinueConversationPayload(content: [:]) == nil)
        #expect(AssistContinueConversationPayload(content: ["afterSpeech": "yes"]) == nil)
    }
}
