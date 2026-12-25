import Foundation
import HAAuthKit

/// The servers the TV is signed in to, kept from one launch to the next: what they are in the
/// defaults, their tokens and client certificates in the keychain.
///
/// The app has one for now. It is a list, as in the iPhone app, so that a second is not a migration.
public final class ServerManager {
    public typealias MakeTokenStore = (Server.Identifier) -> HATokenStore
    public typealias MakeCertificateStore = (Server.Identifier) -> ClientCertificateStore

    private struct Record: Codable {
        let identifier: Server.Identifier
        let info: ServerInfo
    }

    private static let defaultsKey = "servers"

    private let defaults: UserDefaults
    private let makeTokenStore: MakeTokenStore
    private let makeCertificateStore: MakeCertificateStore
    /// The servers are looked up by the dashboards' requests, from any thread, while the user signs out.
    private let lock = NSLock()
    private var servers: [Server] = []

    public var all: [Server] {
        lock.withLock { servers }
    }

    public init(
        defaults: UserDefaults = .standard,
        makeTokenStore: @escaping MakeTokenStore = {
            HAKeychainTokenStore(service: "io.home-assistant.tv.tokens", account: $0.rawValue)
        },
        makeCertificateStore: @escaping MakeCertificateStore = {
            HAKeychainClientCertificateStore(
                service: "io.home-assistant.tv.client-certificates",
                account: $0.rawValue
            )
        }
    ) {
        self.defaults = defaults
        self.makeTokenStore = makeTokenStore
        self.makeCertificateStore = makeCertificateStore
        let records = defaults.data(forKey: Self.defaultsKey)
            .flatMap { try? JSONDecoder().decode([Record].self, from: $0) } ?? []
        // A server whose tokens are gone (the keychain does not come along in a transfer to another
        // Apple TV) is one to sign in to again.
        self.servers = records.compactMap { record in
            let store = makeTokenStore(record.identifier)
            guard store.read()?.refreshToken.isEmpty == false else {
                return nil
            }
            return Server(
                identifier: record.identifier,
                info: record.info,
                tokenStore: store,
                certificate: makeCertificateStore(record.identifier).read()
            )
        }
    }

    /// Keeps a server the TV has just signed in to, with the tokens and the client certificate it was given.
    public func add(_ info: ServerInfo, token: HATokenInfo, certificate: HAClientCertificate? = nil) -> Server {
        let identifier = Server.Identifier(rawValue: UUID().uuidString)
        let store = makeTokenStore(identifier)
        store.update { $0 = token }
        if let certificate {
            makeCertificateStore(identifier).save(certificate)
        }
        let server = Server(identifier: identifier, info: info, tokenStore: store, certificate: certificate)
        update { $0.append(server) }
        return server
    }

    /// Whether the client certificate of a server is where the next launch will look for it. The keychain does
    /// not say when it could not keep one.
    public func isCertificateKept(of server: Server) -> Bool {
        makeCertificateStore(server.identifier).read() == server.http.certificate
    }

    /// Forgets a server, its tokens and its client certificate. Ending the session on the server is
    /// ``Server/session()``'s.
    public func remove(_ server: Server) {
        makeTokenStore(server.identifier).update { $0 = nil }
        makeCertificateStore(server.identifier).remove()
        update { $0.removeAll { $0.identifier == server.identifier } }
    }

    private func update(_ change: (inout [Server]) -> Void) {
        lock.withLock {
            change(&servers)
            let records = servers.map { Record(identifier: $0.identifier, info: $0.info) }
            defaults.set(try? JSONEncoder().encode(records), forKey: Self.defaultsKey)
        }
    }
}
