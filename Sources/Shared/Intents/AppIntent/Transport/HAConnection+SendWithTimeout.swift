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
            // The answer and the deadline race; only the first one resumes.
            func settle(_ result: Result<HAData, Error>) -> Bool {
                let isFirst = settled.mutate { settled -> Bool in
                    defer { settled = true }
                    return !settled
                }
                if isFirst {
                    continuation.resume(with: result)
                }
                return isFirst
            }

            let sent = send(request) { result in
                _ = settle(result.mapError { $0 as Error })
            }
            Task {
                try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
                if settle(.failure(ShortcutAppIntentError(L10n.AppIntents.Error.timedOut(Int(timeout))))) {
                    sent.cancel()
                }
            }
        }
    }
}
