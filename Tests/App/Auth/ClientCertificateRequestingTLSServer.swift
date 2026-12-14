import Foundation
import Network
import Security

/// A TLS listener on the loopback interface that, like a server set up for mutual TLS, asks every
/// client for a certificate. It presents the self-signed fixture certificate as its own, remembers
/// which certificates clients presented, and can answer the request that follows.
final class ClientCertificateRequestingTLSServer {
    enum SetupError: Error {
        case identity(OSStatus)
    }

    private let listener: NWListener
    private let queue = DispatchQueue(label: "client-certificate-requesting-tls-server.listener")
    private let presented = PresentedCertificates()

    /// The subjects of the certificates clients presented, in the order they connected.
    var presentedClientCertificates: [String] { presented.subjects }

    /// - Parameter response: sent to a client once its request arrived; without one the connection
    ///   is closed as soon as anything was received.
    init(response: String? = nil) throws {
        let identity = try Self.fixtureIdentity()
        let tls = NWProtocolTLS.Options()
        let security = tls.securityProtocolOptions
        if let secIdentity = sec_identity_create(identity) {
            sec_protocol_options_set_local_identity(security, secIdentity)
        }
        sec_protocol_options_set_peer_authentication_required(security, true)
        sec_protocol_options_set_verify_block(security, { [presented] _, trust, complete in
            presented.record(sec_trust_copy_ref(trust).takeRetainedValue())
            complete(true)
        }, queue)

        let parameters = NWParameters(tls: tls)
        parameters.requiredLocalEndpoint = .hostPort(host: .ipv4(.loopback), port: .any)
        self.listener = try NWListener(using: parameters)
        listener.newConnectionHandler = { [queue] connection in
            connection.start(queue: queue)
            connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { _, _, _, _ in
                guard let response else {
                    return connection.cancel()
                }
                connection.send(content: Data(response.utf8), completion: .contentProcessed { _ in
                    connection.cancel()
                })
            }
        }
        listener.start(queue: queue)
    }

    /// The certificate the server presents, for a client that has to be told to trust it.
    static func certificate() throws -> SecCertificate {
        var certificate: SecCertificate?
        let status = try SecIdentityCopyCertificate(fixtureIdentity(), &certificate)
        guard let certificate else {
            throw SetupError.identity(status)
        }
        return certificate
    }

    /// The certificates clients presented; the handshake reports them on the listener's queue while
    /// a test reads them from its own.
    private final class PresentedCertificates: @unchecked Sendable {
        private let lock = NSLock()
        private var recorded: [String] = []

        var subjects: [String] {
            lock.withLock { recorded }
        }

        func record(_ trust: SecTrust) {
            let leaf = (SecTrustCopyCertificateChain(trust) as? [SecCertificate])?.first
            let subject = leaf.flatMap { SecCertificateCopySubjectSummary($0) as String? } ?? ""
            lock.withLock { recorded.append(subject) }
        }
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
