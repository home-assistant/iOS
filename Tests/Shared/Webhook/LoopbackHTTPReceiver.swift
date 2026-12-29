import Foundation
import Network

/// A server on this device that keeps the one request it is sent, as it came over the connection. A
/// stubbed `URLProtocol` is not handed the body of a file's upload.
final class LoopbackHTTPReceiver: @unchecked Sendable {
    struct Request {
        let head: String
        let body: Data
    }

    static let answer = "done"

    private let listener: NWListener
    private let queue = DispatchQueue(label: "LoopbackHTTPReceiver")
    private var buffer = Data()
    private var request: Request?

    init() throws {
        let parameters = NWParameters.tcp
        parameters.requiredLocalEndpoint = .hostPort(host: "127.0.0.1", port: .any)
        self.listener = try NWListener(using: parameters)
    }

    /// The request, once it was answered.
    var received: Request? {
        queue.sync { request }
    }

    /// Listens, and says where.
    func start() async throws -> URL {
        listener.newConnectionHandler = { [weak self] connection in
            guard let self else { return }
            connection.start(queue: queue)
            receive(on: connection)
        }
        let port: UInt16 = try await withCheckedThrowingContinuation { continuation in
            listener.stateUpdateHandler = { [listener] state in
                switch state {
                case .ready:
                    listener.stateUpdateHandler = nil
                    continuation.resume(returning: listener.port?.rawValue ?? 0)
                case let .failed(error):
                    listener.stateUpdateHandler = nil
                    continuation.resume(throwing: error)
                default:
                    break
                }
            }
            listener.start(queue: queue)
        }
        return URL(string: "http://127.0.0.1:\(port)")!
    }

    func stop() {
        listener.cancel()
    }

    private func receive(on connection: NWConnection) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 1 << 20) { [weak self] data, _, isDone, error in
            guard let self else { return }
            buffer.append(data ?? Data())
            if let request = wholeRequest() {
                self.request = request
                answer(on: connection)
            } else if !isDone, error == nil {
                receive(on: connection)
            }
        }
    }

    /// What was received, once it is as long as its head says.
    private func wholeRequest() -> Request? {
        guard let end = buffer.range(of: Data("\r\n\r\n".utf8)) else {
            return nil
        }
        let head = String(decoding: buffer[..<end.lowerBound], as: UTF8.self)
        let length = head.components(separatedBy: "\r\n")
            .first { $0.lowercased().hasPrefix("content-length:") }
            .flatMap { Int($0.drop { $0 != ":" }.dropFirst().trimmingCharacters(in: .whitespaces)) }
        let body = buffer[end.upperBound...]
        guard let length, body.count >= length else {
            return nil
        }
        return Request(head: head, body: Data(body))
    }

    private func answer(on connection: NWConnection) {
        let answer =
            "HTTP/1.1 200 OK\r\nContent-Length: \(Self.answer.utf8.count)\r\nConnection: close\r\n\r\n\(Self.answer)"
        connection.send(content: Data(answer.utf8), completion: .contentProcessed { _ in connection.cancel() })
    }
}
