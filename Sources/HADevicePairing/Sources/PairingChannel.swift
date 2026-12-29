import Foundation
import Network

/// One connection between the two devices, carrying whole messages: each is sent after its length.
final class PairingChannel: @unchecked Sendable {
    /// More than any message takes, one with a client certificate and those that signed it included. A length
    /// above it is not one of ours, and is not waited for.
    private static let maximumLength = 256 * 1024
    private static let prefixLength = 4

    private let connection: NWConnection
    private let queue = DispatchQueue(label: "io.home-assistant.pairing.channel")

    init(_ connection: NWConnection) {
        self.connection = connection
    }

    /// Opens the connection, and waits until it is.
    ///
    /// - Throws: ``PairingError/unreachable`` when it is not open within `timeout`.
    func open(timeout: Duration) async throws {
        try await withTimeout(timeout) { [self] in
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                let outcome = SingleOutcome(continuation)
                connection.stateUpdateHandler = { state in
                    switch state {
                    case .ready:
                        outcome.resume(with: .success(()))
                    case .failed, .cancelled:
                        outcome.resume(with: .failure(PairingError.unreachable))
                    default:
                        // `waiting` too: the first attempt waits there while the system asks the user
                        // about the local network.
                        break
                    }
                }
                connection.start(queue: queue)
            }
        }
    }

    func send(_ message: Data) async throws {
        let length = withUnsafeBytes(of: UInt32(message.count).bigEndian) { Data($0) }
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            connection.send(content: length + message, completion: .contentProcessed { error in
                if error == nil {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: PairingError.unreachable)
                }
            })
        }
    }

    func receive(timeout: Duration) async throws -> Data {
        try await withTimeout(timeout) { [self] in
            let prefix = try await receive(count: Self.prefixLength)
            let length = prefix.reduce(0) { $0 << 8 | Int($1) }
            guard length > 0, length <= Self.maximumLength else {
                throw PairingError.invalidMessage
            }
            return try await receive(count: length)
        }
    }

    func close() {
        connection.cancel()
    }

    private func receive(count: Int) async throws -> Data {
        try await withCheckedThrowingContinuation { continuation in
            connection.receive(minimumIncompleteLength: count, maximumLength: count) { data, _, _, _ in
                if let data, data.count == count {
                    continuation.resume(returning: data)
                } else {
                    continuation.resume(throwing: PairingError.unreachable)
                }
            }
        }
    }

    /// Runs `work`, closing the connection when it takes longer than `timeout`: that is what makes
    /// whatever `work` was waiting for give up.
    private func withTimeout<Value: Sendable>(
        _ timeout: Duration,
        _ work: @escaping @Sendable () async throws -> Value
    ) async throws -> Value {
        let deadline = Task { [connection] in
            try await Task.sleep(for: timeout)
            connection.cancel()
        }
        defer { deadline.cancel() }
        return try await withTaskCancellationHandler(operation: work) { [connection] in
            connection.cancel()
        }
    }
}
