@testable import Shared
import Testing

struct AssistRunEndPayloadTests {
    @Test(arguments: [
        AssistRunEndPayload(requestId: "stream", listensAgain: true, afterSpeech: true),
        AssistRunEndPayload(requestId: "stream", listensAgain: true, afterSpeech: false),
        AssistRunEndPayload(requestId: nil, listensAgain: false, afterSpeech: false),
    ])
    func roundTripsThroughItsWireContent(payload: AssistRunEndPayload) {
        #expect(AssistRunEndPayload(content: payload.content) == payload)
    }

    @Test func aWrittenPromptSendsNoRequestId() {
        let content = AssistRunEndPayload(requestId: nil, listensAgain: false, afterSpeech: false).content
        #expect(content["requestId"] == nil)
    }

    @Test func contentWithoutTheFlagsIsUnreadable() {
        #expect(AssistRunEndPayload(content: [:]) == nil)
        #expect(AssistRunEndPayload(content: ["listensAgain": true]) == nil)
        #expect(AssistRunEndPayload(content: ["listensAgain": "yes", "afterSpeech": false]) == nil)
    }
}
