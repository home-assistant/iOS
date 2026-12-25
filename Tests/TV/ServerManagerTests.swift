import Foundation
@testable import Shared
import Testing

struct ServerManagerTests {
    private final class Stores {
        var byServer: [String: HAInMemoryTokenStore] = [:]
        func store(_ identifier: Server.Identifier) -> HATokenStore {
            if let store = byServer[identifier.rawValue] {
                return store
            }
            let store = HAInMemoryTokenStore()
            byServer[identifier.rawValue] = store
            return store
        }
    }

    private let info = ServerInfo(name: "Demo", urls: [URL(string: "http://192.168.1.2:8123")!], clientID: "client")
    private let token = HATokenInfo(accessToken: "access", refreshToken: "refresh", expiration: .distantFuture)
    private let stores = Stores()

    private func withDefaults(_ body: (UserDefaults) throws -> Void) throws {
        let name = "ServerManagerTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removeObject(forKey: "servers") }
        try body(defaults)
    }

    @Test func isStillSignedInAtTheNextLaunch() throws {
        try withDefaults { defaults in
            let server = ServerManager(defaults: defaults, makeTokenStore: stores.store).add(info, token: token)
            let next = ServerManager(defaults: defaults, makeTokenStore: stores.store)
            #expect(next.all.map(\.identifier) == [server.identifier])
            #expect(next.all.first?.info == info)
            #expect(next.all.first?.tokens.currentToken == token)
        }
    }

    private final class CertificateStore: ClientCertificateStore {
        var certificate: HAClientCertificate?
        func read() -> HAClientCertificate? { certificate }
        func save(_ certificate: HAClientCertificate) { self.certificate = certificate }
        func remove() { certificate = nil }
    }

    /// It is needed at the next launch, and gone once signed out.
    @Test func theClientCertificateIsKeptAsLongAsTheServer() throws {
        let certificate = try HAClientCertificate(
            pkcs12: ClientCertificateFixtures.oneP12,
            password: ClientCertificateFixtures.password
        )
        let kept = CertificateStore()
        try withDefaults { defaults in
            func manager() -> ServerManager {
                ServerManager(defaults: defaults, makeTokenStore: stores.store, makeCertificateStore: { _ in kept })
            }
            let server = manager().add(info, token: token, certificate: certificate)
            #expect(server.http.certificate == certificate)
            let next = manager()
            #expect(next.all.first?.http.certificate == certificate)
            try next.remove(#require(next.all.first))
            #expect(kept.certificate == nil)
        }
    }

    @Test func theTokensAreNotInTheDefaults() throws {
        try withDefaults { defaults in
            _ = ServerManager(defaults: defaults, makeTokenStore: stores.store).add(info, token: token)
            let data = try #require(defaults.data(forKey: "servers"))
            #expect(!String(decoding: data, as: UTF8.self).contains("refresh"))
        }
    }

    @Test func aServerThatIsRemovedLeavesNothing() throws {
        try withDefaults { defaults in
            let manager = ServerManager(defaults: defaults, makeTokenStore: stores.store)
            let server = manager.add(info, token: token)
            manager.remove(server)
            #expect(manager.all.isEmpty)
            #expect(stores.store(server.identifier).read() == nil)
            #expect(ServerManager(defaults: defaults, makeTokenStore: stores.store).all.isEmpty)
        }
    }

    @Test func aServerWithoutTokensIsOneToSignInToAgain() throws {
        try withDefaults { defaults in
            _ = ServerManager(defaults: defaults, makeTokenStore: stores.store).add(info, token: token)
            let next = ServerManager(defaults: defaults, makeTokenStore: { _ in HAInMemoryTokenStore() })
            #expect(next.all.isEmpty)
        }
    }

    /// The server may not answer, and what is left to end there does not need what the TV kept.
    @Test func aServerIsForgottenBeforeItsSessionIsEnded() throws {
        try withDefaults { defaults in
            let servers = ServerManager(defaults: defaults, makeTokenStore: stores.store)
            let server = servers.add(info, token: token)
            let session = server.session()
            servers.remove(server)
            #expect(server.tokens.currentToken == nil)
            #expect(session.currentToken == token)
            #expect(ServerManager(defaults: defaults, makeTokenStore: stores.store).all.isEmpty)
        }
    }

    @Test func serversAreLookedUpWhileOthersComeAndGo() async throws {
        let defaults = try #require(UserDefaults(suiteName: "ServerManagerTests-\(UUID().uuidString)"))
        let servers = ServerManager(defaults: defaults, makeTokenStore: { _ in HAInMemoryTokenStore() })
        await withTaskGroup(of: Void.self) { group in
            for _ in 0 ..< 50 {
                group.addTask { [info, token] in servers.remove(servers.add(info, token: token)) }
                group.addTask { _ = servers.all.first?.identifier }
            }
        }
        #expect(servers.all.isEmpty)
    }
}
