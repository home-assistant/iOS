import Foundation

/// Follows a watch Assist request to the end of its run, and decides when the watch listens again
/// after the pipeline answered a spoken request with a question: once the response has been heard,
/// or right away when nothing is spoken. A written prompt is answered by writing, so it never opens
/// the microphone.
///
/// Compiled on every platform (not just watchOS), as `WatchAssistAudioStream` is, so it stays
/// testable from the iOS unit-test target. Used from the main queue only.
public final class WatchAssistFollowUp {
    /// The watch should start recording the answer.
    public var onListenAgain: (() -> Void)?

    /// The request whose run is followed: its audio stream or recording, `nil` for a written prompt.
    private var requestId: String?
    private var isVoiceRequest = false
    private var isAwaitingRunEnd = false
    private var isSpeaking = false
    private var hasSpoken = false
    private var listensAfterSpeech = false

    public init() {}

    /// Whether the watch still needs to hear from the iPhone about this request: the end of its run,
    /// or the speech of a question it listens after. Messages the watch missed come with the
    /// iPhone's `pong`, so it keeps pinging until then.
    public var needsPhone: Bool {
        isAwaitingRunEnd || (listensAfterSpeech && !isSpeaking)
    }

    /// A new request went out, and the previous one is over.
    /// - Parameters:
    ///   - requestId: The request's audio stream or recording; `nil` for a written prompt.
    ///   - phoneReportsRunEnd: Whether the iPhone says when the run ends. An older one does not, and
    ///     the watch does not wait for it.
    public func requestStarted(requestId: String?, phoneReportsRunEnd: Bool) {
        self.requestId = requestId
        isVoiceRequest = requestId != nil
        isAwaitingRunEnd = phoneReportsRunEnd
        isSpeaking = false
        hasSpoken = false
        listensAfterSpeech = false
    }

    /// The watch started speaking the response, from the server's audio or on device.
    public func speechStarted() {
        isSpeaking = true
    }

    /// The response finished speaking, or could not be spoken.
    public func speechEnded() {
        isSpeaking = false
        hasSpoken = true
        guard listensAfterSpeech else { return }
        listensAfterSpeech = false
        listenAgain()
    }

    /// The run of request `payload.requestId` ended. When the response was a question, the watch
    /// listens for the answer once the response has been spoken, which may not have started yet: its
    /// message can still be on its way.
    public func runEnded(_ payload: AssistRunEndPayload) {
        guard isAwaitingRunEnd, payload.requestId == requestId else { return }
        isAwaitingRunEnd = false
        guard payload.listensAgain, isVoiceRequest else { return }
        if payload.afterSpeech, !hasSpoken {
            listensAfterSpeech = true
        } else {
            listenAgain()
        }
    }

    /// The session ended or the run failed: nothing is left to answer.
    public func cancel() {
        requestId = nil
        isVoiceRequest = false
        isAwaitingRunEnd = false
        isSpeaking = false
        hasSpoken = false
        listensAfterSpeech = false
    }

    private func listenAgain() {
        // The answer is a request of its own.
        isVoiceRequest = false
        onListenAgain?()
    }
}
