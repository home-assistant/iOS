import Foundation
import HAKit

/// One request on its way: its answer, its time running out and its caller giving up all end it, and
/// only the first of them counts.
///
/// HAKit keeps a request until there is a connection to send it on, and says nothing about one that
/// is cancelled, so waiting for it alone could wait forever.
final class PendingRequest: @unchecked Sendable {
    private static let timeout: Duration = .seconds(30)

    private let lock = NSLock()
    private var continuation: CheckedContinuation<HAData, Error>?
    private var token: HACancellable?
    private var isOver = false

    func value(of request: HARequest, on connection: HAConnection) async throws -> HAData {
        let deadline = Task { [weak self] in
            try await Task.sleep(for: Self.timeout)
            self?.finish(.failure(URLError(.timedOut)))
        }
        defer { deadline.cancel() }
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                let isOver = lock.withLock {
                    self.continuation = continuation
                    return self.isOver
                }
                guard !isOver else {
                    finish(.failure(CancellationError()))
                    return
                }
                // HAKit numbers its messages as they are sent, and the server drops one whose number
                // is not higher than the last: sends are kept to one thread.
                Task { @MainActor in
                    let token = connection.send(request) { result in
                        self.finish(result.mapError { $0 as Error })
                    }
                    self.lock.withLock { self.token = token }
                }
            }
        } onCancel: {
            finish(.failure(CancellationError()))
        }
    }

    private func finish(_ result: Result<HAData, Error>) {
        let (continuation, token) = lock.withLock {
            defer {
                self.continuation = nil
                isOver = true
            }
            return (self.continuation, self.token)
        }
        if case .failure = result {
            token?.cancel()
        }
        continuation?.resume(with: result)
    }
}
