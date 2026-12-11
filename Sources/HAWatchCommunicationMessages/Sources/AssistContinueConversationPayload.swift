import Foundation

/// Payload of an `assistContinueConversation` message (phone → watch): whether the response is
/// spoken, so the watch waits for it to finish before it listens again. Key names cross the wire —
/// never rename them.
public struct AssistContinueConversationPayload: Equatable {
    public let afterSpeech: Bool

    public init(afterSpeech: Bool) {
        self.afterSpeech = afterSpeech
    }

    public init?(content: [String: Any]) {
        guard let afterSpeech = content["afterSpeech"] as? Bool else { return nil }
        self.afterSpeech = afterSpeech
    }

    public var content: [String: Any] {
        ["afterSpeech": afterSpeech]
    }
}
