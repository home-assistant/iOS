import Foundation
@testable import Shared
import Testing
@testable import TVApp

/// Keeping what a phone signed the TV in to.
@MainActor
struct TVSessionTests {
    private final class CertificateStore: ClientCertificateStore {
        private let isFull: Bool
        private var certificate: HAClientCertificate?

        init(isFull: Bool) {
            self.isFull = isFull
        }

        func read() -> HAClientCertificate? { certificate }
        func save(_ certificate: HAClientCertificate) {
            if !isFull {
                self.certificate = certificate
            }
        }

        func remove() { certificate = nil }
    }

    private let info = ServerInfo(name: "Demo", urls: [], clientID: "client")
    private let token = HATokenInfo(accessToken: "access", refreshToken: "refresh", expiration: .distantFuture)

    private func servers(isFull: Bool) throws -> ServerManager {
        let store = CertificateStore(isFull: isFull)
        let tokens = HAInMemoryTokenStore()
        return try ServerManager(
            defaults: #require(UserDefaults(suiteName: "TVSessionTests-\(UUID().uuidString)")),
            makeTokenStore: { _ in tokens },
            makeCertificateStore: { _ in store }
        )
    }

    private func certificate() throws -> HAClientCertificate {
        try HAClientCertificate(
            pkcs12: ClientCertificateFixtures.oneP12,
            password: ClientCertificateFixtures.password
        )
    }

    /// The phone is answered in between.
    @Test func theHomeIsShownOnceThePhoneIsAnswered() throws {
        let servers = try servers(isFull: false)
        let session = TVSession(servers: servers)
        let goOn = try #require(session.keep(info, token: token, certificate: certificate()))
        #expect(servers.all.count == 1)
        #expect(session.home == nil)
        goOn()
        #expect(session.home?.server === servers.all.first)
    }

    /// It would be signed out for good at the next launch, without a word.
    @Test func aServerWhoseCertificateIsNotKeptIsNotKeptEither() throws {
        let servers = try servers(isFull: true)
        let session = TVSession(servers: servers)
        let goOn = try session.keep(info, token: token, certificate: certificate())
        #expect(goOn == nil)
        #expect(servers.all.isEmpty)
        let plain = session.keep(info, token: token)
        #expect(plain != nil)
    }
}
