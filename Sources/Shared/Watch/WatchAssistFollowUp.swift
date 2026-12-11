import Foundation

/// Decides when the watch listens again after the pipeline answered a spoken request with a
/// question: once the response has been heard, or right away when nothing is spoken. A written
/// prompt is answered by writing, so it never opens the microphone.
///
/// Compiled on every platform (not just watchOS), as `WatchAssistAudioStream` is, so it stays
/// testable from the iOS unit-test target. Used from the main queue only.
public final class WatchAssistFollowUp {
    /// The watch should start recording the answer.
    public var onListenAgain: (() -> Void)?

    private var isVoiceRequest = false
    private var isSpeaking = false
    private var listensAfterSpeech = false

    public init() {}

    /// A new request went out, spoken or written, and the previous one is over.
    public func requestStarted(byVoice: Bool) {
        isVoiceRequest = byVoice
        isSpeaking = false
        listensAfterSpeech = false
    }

    /// The watch started speaking the response, from the server's audio or on device.
    public func speechStarted() {
        isSpeaking = true
    }

    /// The response finished speaking, or could not be spoken.
    public func speechEnded() {
        isSpeaking = false
        guard listensAfterSpeech else { return }
        listensAfterSpeech = false
        listenAgain()
    }

    /// The iPhone says the response was a question. `afterSpeech` tells whether the response is
    /// spoken; if it still is, the watch listens once it is done.
    public func phoneAskedToListenAgain(afterSpeech: Bool) {
        guard isVoiceRequest else { return }
        if afterSpeech, isSpeaking {
            listensAfterSpeech = true
        } else {
            listenAgain()
        }
    }

    /// The session ended or the run failed: nothing is left to answer.
    public func cancel() {
        isVoiceRequest = false
        isSpeaking = false
        listensAfterSpeech = false
    }

    private func listenAgain() {
        // The answer is a request of its own.
        isVoiceRequest = false
        onListenAgain?()
    }
}
