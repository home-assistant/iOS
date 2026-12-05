import Foundation
import Network
import Security

/// A TLS listener on the loopback interface that, like a server set up for mutual TLS, asks every
/// client for a certificate. It presents the self-signed fixture certificate as its own.
final class ClientCertificateRequestingTLSServer {
    enum SetupError: Error {
        case identity(OSStatus)
    }

    private let listener: NWListener
    private let queue = DispatchQueue(label: "client-certificate-requesting-tls-server.listener")

    init() throws {
        let identity = try Self.fixtureIdentity()
        let tls = NWProtocolTLS.Options()
        let security = tls.securityProtocolOptions
        if let secIdentity = sec_identity_create(identity) {
            sec_protocol_options_set_local_identity(security, secIdentity)
        }
        sec_protocol_options_set_peer_authentication_required(security, true)
        sec_protocol_options_set_verify_block(security, { _, _, complete in complete(true) }, queue)

        let parameters = NWParameters(tls: tls)
        parameters.requiredLocalEndpoint = .hostPort(host: .ipv4(.loopback), port: .any)
        self.listener = try NWListener(using: parameters)
        listener.newConnectionHandler = { [queue] connection in
            connection.start(queue: queue)
            connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { _, _, _, _ in
                connection.cancel()
            }
        }
        listener.start(queue: queue)
    }

    private static func fixtureIdentity() throws -> SecIdentity {
        var items: CFArray?
        let options = [kSecImportExportPassphrase as String: ClientCertificateFixture.password]
        let status = SecPKCS12Import(ClientCertificateFixture.data as CFData, options as CFDictionary, &items)
        guard status == errSecSuccess,
              let first = (items as? [[String: Any]])?.first,
              let identity = first[kSecImportItemIdentity as String] else {
            throw SetupError.identity(status)
        }
        // swiftlint:disable:next force_cast
        return identity as! SecIdentity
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
