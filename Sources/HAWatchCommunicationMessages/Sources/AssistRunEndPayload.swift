import Foundation

/// Payload of an `assistRunEnd` message (phone → watch): the run of the watch's request ended, and
/// whether the watch listens again for the answer to a question, once it has spoken the response
/// if it speaks one. Key names cross the wire — never rename them.
public struct AssistRunEndPayload: Equatable, Sendable {
    /// The watch's audio stream or recording the run answered; `nil` for a written prompt.
    public let requestId: String?
    public let listensAgain: Bool
    public let afterSpeech: Bool

    public init(requestId: String?, listensAgain: Bool, afterSpeech: Bool) {
        self.requestId = requestId
        self.listensAgain = listensAgain
        self.afterSpeech = afterSpeech
    }

    public init?(content: [String: Any]) {
        guard let listensAgain = content["listensAgain"] as? Bool,
              let afterSpeech = content["afterSpeech"] as? Bool else { return nil }
        self.requestId = content["requestId"] as? String
        self.listensAgain = listensAgain
        self.afterSpeech = afterSpeech
    }

    public var content: [String: Any] {
        var content: [String: Any] = ["listensAgain": listensAgain, "afterSpeech": afterSpeech]
        if let requestId {
            content["requestId"] = requestId
        }
        return content
    }
}
