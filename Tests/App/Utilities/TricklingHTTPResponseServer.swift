import Foundation
import Network

/// Serves a response body on loopback a piece at a time, chunked and without a length, the way
/// Home Assistant streams speech it is still producing. Every connection gets the whole body.
final class TricklingHTTPResponseServer {
    private let listener: NWListener
    private let queue = DispatchQueue(label: "trickling-http-response-server.listener")
    private var connections: [NWConnection] = []
    private var finished = 0

    /// - Parameters:
    ///   - pieceSize: How many bytes go out at a time.
    ///   - interval: How long the server waits between pieces.
    init(body: Data, contentType: String, pieceSize: Int, interval: TimeInterval) throws {
        let parameters = NWParameters.tcp
        parameters.requiredLocalEndpoint = .hostPort(host: .ipv4(.loopback), port: .any)
        self.listener = try NWListener(using: parameters)
        let head = "HTTP/1.1 200 OK\r\nContent-Type: \(contentType)\r\nTransfer-Encoding: chunked\r\n\r\n"
        listener.newConnectionHandler = { [weak self, queue] connection in
            self?.connections.append(connection)
            connection.start(queue: queue)
            connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { _, _, _, _ in
                connection.send(content: Data(head.utf8), completion: .contentProcessed { _ in })
                self?.send(body, from: 0, pieceSize: pieceSize, interval: interval, on: connection)
            }
        }
        listener.start(queue: queue)
    }

    /// Whether any connection has received the whole body.
    var hasFinishedSending: Bool {
        queue.sync { finished > 0 }
    }

    private func send(
        _ body: Data,
        from offset: Int,
        pieceSize: Int,
        interval: TimeInterval,
        on connection: NWConnection
    ) {
        guard offset < body.count else {
            finished += 1
            connection.send(content: Data("0\r\n\r\n".utf8), completion: .contentProcessed { _ in })
            return
        }
        let piece = body.subdata(in: offset ..< min(offset + pieceSize, body.count))
        let framed = Data("\(String(piece.count, radix: 16))\r\n".utf8) + piece + Data("\r\n".utf8)
        connection.send(content: framed, completion: .contentProcessed { _ in })
        queue.asyncAfter(deadline: .now() + interval) { [weak self] in
            self?.send(body, from: offset + piece.count, pieceSize: pieceSize, interval: interval, on: connection)
        }
    }

    func waitForPort() async -> UInt16? {
        var port: UInt16?
        _ = await LoadTolerantDeadline.waitUntil { [listener] in
            if case .ready = listener.state {
                port = listener.port?.rawValue
            }
            return port != nil
        }
        return port
    }

    func stop() {
        queue.sync {
            connections.forEach { $0.cancel() }
            connections.removeAll()
        }
        listener.cancel()
    }
}
