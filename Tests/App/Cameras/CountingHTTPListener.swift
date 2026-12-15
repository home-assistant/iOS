import Foundation
import Network

/// A listener on the loopback interface that records the request line of every HTTP request it
/// gets and refuses each with a 500.
final class CountingHTTPListener {
    private let listener: NWListener
    private let queue = DispatchQueue(label: "counting-http-listener")
    private let lock = NSLock()
    private var receivedRequestLines: [String] = []

    var requestLines: [String] {
        lock.withLock { receivedRequestLines }
    }

    init() throws {
        let parameters = NWParameters.tcp
        parameters.requiredLocalEndpoint = .hostPort(host: .ipv4(.loopback), port: .any)
        self.listener = try NWListener(using: parameters)
        listener.newConnectionHandler = { [weak self, queue] connection in
            connection.start(queue: queue)
            connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { data, _, _, _ in
                if let self, let data, let line = String(data: data, encoding: .utf8)?
                    .components(separatedBy: "\r\n").first {
                    self.lock.withLock { self.receivedRequestLines.append(line) }
                }
                let response = "HTTP/1.1 500 Internal Server Error\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
                connection.send(content: Data(response.utf8), completion: .contentProcessed { _ in
                    connection.cancel()
                })
            }
        }
        listener.start(queue: queue)
    }

    func waitForPort() async -> UInt16? {
        var port: UInt16?
        _ = await LoadTolerantDeadline.waitUntil {
            if case .ready = listener.state {
                port = listener.port?.rawValue
            }
            return port != nil
        }
        return port
    }

    func stop() {
        listener.cancel()
    }
}
