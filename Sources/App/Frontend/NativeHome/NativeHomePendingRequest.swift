import Foundation
import HAKit

/// One-shot ownership of the continuation of a request to the server, so that exactly one of the
/// reply and a cancellation resumes it, whichever comes first.
///
/// HAKit drops a cancelled request's completion handler without calling it, so a bare continuation
/// around `send` could be left waiting forever.
final class NativeHomePendingRequest: @unchecked Sendable {
    private let lock = NSLock()
    private var continuation: CheckedContinuation<HAData?, Never>?
    private var token: HACancellable?
    private var isSettled = false
    /// A reply that landed before ``adopt(continuation:token:)`` ran, which `send` is free to
    /// cause by calling back synchronously.
    private var earlyResult: HAData?

    /// Takes the continuation and the request in flight, resuming at once if the request settled
    /// while it was being handed over.
    func adopt(continuation: CheckedContinuation<HAData?, Never>, token: HACancellable) {
        lock.lock()
        guard !isSettled else {
            let result = earlyResult
            lock.unlock()
            token.cancel()
            continuation.resume(returning: result)
            return
        }
        self.continuation = continuation
        self.token = token
        lock.unlock()
    }

    /// Settles the request with the server's reply, or `nil` for a failure.
    func finish(with data: HAData?) {
        lock.lock()
        guard !isSettled else {
            lock.unlock()
            return
        }
        isSettled = true
        earlyResult = data
        let continuation = continuation
        self.continuation = nil
        token = nil
        lock.unlock()
        continuation?.resume(returning: data)
    }

    /// Settles the request with nothing and stops waiting for the server.
    func cancel() {
        lock.lock()
        guard !isSettled else {
            lock.unlock()
            return
        }
        isSettled = true
        let continuation = continuation
        let token = token
        self.continuation = nil
        self.token = nil
        lock.unlock()
        token?.cancel()
        continuation?.resume(returning: nil)
    }
}
