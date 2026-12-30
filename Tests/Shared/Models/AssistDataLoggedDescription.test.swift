import Foundation
import HAKit
@testable import Shared
import Testing

/// What is said to Assist and what it answers is named in a log, not written out.
struct AssistDataLoggedDescriptionTests {
    private func data(_ value: [String: Any]) throws -> AssistResponse.AssistData {
        try AssistResponse.AssistData(data: HAData(value: value))
    }

    @Test func theWordsOfARunAreNamedNotWritten() throws {
        let data = try data([
            "language": "en",
            "runner_data": ["stt_binary_handler_id": 1, "timeout": 300],
            "stt_output": ["text": "call doctor Jansen"],
            "intent_output": [
                "response": ["speech": ["plain": ["speech": "Calling doctor Jansen"]]],
                "conversation_id": "01MB3SC5",
                "continue_conversation": true,
            ],
            "chat_log_delta": ["role": "assistant", "content": "Calling"],
            "tts_output": ["url": "/api/tts_proxy/secret-token.mp3", "stream_response": true],
            "tts_start_streaming": true,
            "code": "stt-no-text-recognized",
            "message": "No text recognized",
        ])

        let logged = data.loggedDescription

        #expect(!logged.contains("Jansen"))
        #expect(!logged.contains("Calling"))
        #expect(!logged.contains("secret-token"))
        #expect(
            logged == "language: en, runnerData: RunnerData(sttBinaryHandlerId: Optional(1), timeout: Optional(300)), "
                + "sttOutput: <Assist request>, intentOutput: <Assist response>, continueConversation: true, "
                + "chatLogDelta: <Assist response>, ttsOutput: <audio URL>, streamResponse: true, "
                + "ttsStartStreaming: true, code: stt-no-text-recognized, message: No text recognized"
        )
    }

    @Test func anEventWithoutDataSaysNothing() throws {
        let empty = try data([:])

        #expect(empty.loggedDescription == "")
    }

    @Test func aLogHoldsTheWordsOnlyWhileDeveloping() throws {
        let data = try data(["stt_output": ["text": "call doctor Jansen"]])

        #expect(AssistService.logged(data, isRedacted: true) == "sttOutput: <Assist request>")
        #expect(AssistService.logged(data, isRedacted: false).contains("call doctor Jansen"))
        #expect(AssistService.logged(nil, isRedacted: true) == "nil")
    }
}
