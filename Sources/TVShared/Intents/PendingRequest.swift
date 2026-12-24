import Foundation
import HAKit

/// One request on its way: its answer, its time running out and its caller giving up all end it, and
/// only the first of them counts.
///
/// HAKit keeps a request until there is a connection to send it on, and says nothing about one that
/// is cancelled, so waiting for it alone could wait forever.
public final class PendingRequest: @unchecked Sendable {
    private let timeout: Duration

    private let lock = NSLock()
    private var continuation: CheckedContinuation<HAData, Error>?
    private var token: HACancellable?
    private var isOver = false

    public init(timeout: Duration = .seconds(30)) {
        self.timeout = timeout
    }

    public func value(of request: HARequest, on connection: HAConnection) async throws -> HAData {
        try await value { connection.send(request, completion: $0) }
    }

    /// - Parameter send: Sends the request, and hands back what takes it back.
    func value(
        sending send: @escaping @MainActor (@escaping (Result<HAData, HAError>) -> Void) -> HACancellable
    ) async throws -> HAData {
        let deadline = Task { [weak self, timeout] in
            try await Task.sleep(for: timeout)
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
                    // Given up on before it was its turn: sent now, it would be carried out all the same.
                    guard !self.lock.withLock({ self.isOver }) else {
                        return
                    }
                    let token = send { result in
                        self.finish(result.mapError { $0 as Error })
                    }
                    let isOver = self.lock.withLock {
                        self.token = token
                        return self.isOver
                    }
                    if isOver {
                        token.cancel()
                    }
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
