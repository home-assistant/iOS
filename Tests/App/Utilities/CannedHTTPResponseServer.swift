import Foundation
import Network

final class CannedHTTPResponseServer {
    private let listener: NWListener
    private let queue = DispatchQueue(label: "canned-http-response-server.listener")

    init(response: String) throws {
        let parameters = NWParameters.tcp
        parameters.requiredLocalEndpoint = .hostPort(host: .ipv4(.loopback), port: .any)
        self.listener = try NWListener(using: parameters)
        listener.newConnectionHandler = { [queue] connection in
            connection.start(queue: queue)
            connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { _, _, _, _ in
                connection.send(content: Data(response.utf8), completion: .contentProcessed { _ in
                    connection.cancel()
                })
            }
        }
        listener.start(queue: queue)
    }

    static func httpResponse(status: String, body: String) -> String {
        "HTTP/1.1 \(status)\r\nContent-Length: \(body.utf8.count)\r\nConnection: close\r\n\r\n\(body)"
    }

    static let clientCertificateRequiredResponse = httpResponse(
        status: "400 Bad Request",
        body: "No required SSL certificate was sent"
    )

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
