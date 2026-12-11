import Foundation

/// The response text of an Assist run as the pipeline streams it, message by message, and merged
/// with the final response the run ends with. Messages are separated by a paragraph break, as the
/// frontend does, and the final response — which holds only the last message — is not repeated
/// when it was streamed already.
public struct AssistStreamedResponseText: Equatable {
    /// Everything streamed so far.
    public private(set) var text = ""
    /// The message streaming now, to tell whether the final response is new.
    private var latestMessage = ""
    private var messageStartPending = false

    public init() {}

    /// A new assistant message starts, for example the answer after a tool call.
    public mutating func startMessage() {
        messageStartPending = true
        latestMessage = ""
    }

    public mutating func append(_ chunk: String) {
        guard !chunk.isEmpty else { return }
        if messageStartPending {
            text = Self.joinWithParagraphBreak(text, chunk)
            messageStartPending = false
        } else {
            text += chunk
        }
        latestMessage += chunk
    }

    /// The whole response once the run ends with `response`: what was streamed, followed by the
    /// response when it is not the message streamed last.
    public func merged(withFinalResponse response: String) -> String {
        if text.isEmpty {
            return response
        }
        if latestMessage.trimmingCharacters(in: .whitespacesAndNewlines) ==
            response.trimmingCharacters(in: .whitespacesAndNewlines) {
            return text
        }
        return Self.joinWithParagraphBreak(text, response)
    }

    /// Joins two assistant messages with a paragraph break, counting any line breaks the two texts
    /// already have at the seam.
    public static func joinWithParagraphBreak(_ previous: String, _ next: String) -> String {
        guard !previous.isEmpty, !next.isEmpty else { return previous + next }
        let newlines = previous.reversed().prefix(while: \.isNewline).count + next.prefix(while: \.isNewline).count
        return previous + String(repeating: "\n", count: max(0, 2 - newlines)) + next
    }
}
