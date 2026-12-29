import Foundation
import HAKit

public extension HAConnection {
    /// Sends `request` and waits up to `timeout` for its answer, cancelling the request once that
    /// has passed.
    ///
    /// An intent has to come back with a result, and HAKit itself never gives up on a request.
    func send(_ request: HARequest, timeout: TimeInterval) async throws -> HAData {
        try await withCheckedThrowingContinuation { continuation in
            let settled = HAProtected<Bool>(value: false)
            // The answer and the deadline race; only the first one to claim the result resumes.
            func claim() -> Bool {
                settled.mutate { settled -> Bool in
                    defer { settled = true }
                    return !settled
                }
            }

            let sent = send(request) { result in
                if claim() {
                    continuation.resume(with: result.mapError { $0 as Error })
                }
            }
            Task {
                try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
                // Cancelled before the caller hears about it, so the request is never still
                // pending once the timeout has been reported.
                if claim() {
                    sent.cancel()
                    continuation.resume(throwing: ShortcutAppIntentError(L10n.AppIntents.Error.timedOut(Int(timeout))))
                }
            }
        }
    }
}
