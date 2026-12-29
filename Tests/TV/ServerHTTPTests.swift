import Foundation
@testable import Shared
import Testing

/// Who the TV shows its client certificate to.
struct ServerHTTPTests {
    private final class Sender: NSObject, URLAuthenticationChallengeSender {
        func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
        func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
        func cancel(_ challenge: URLAuthenticationChallenge) {}
    }

    private let urls = [URL(string: "http://192.168.1.2:8123")!, URL(string: "https://Remote.example.com")!]

    private func certificate() throws -> HAClientCertificate {
        try HAClientCertificate(
            pkcs12: ClientCertificateFixtures.oneP12,
            password: ClientCertificateFixtures.password
        )
    }

    private func challenge(
        host: String,
        port: Int = 443,
        method: String = NSURLAuthenticationMethodClientCertificate
    ) -> URLAuthenticationChallenge {
        URLAuthenticationChallenge(
            protectionSpace: URLProtectionSpace(
                host: host,
                port: port,
                protocol: "https",
                realm: nil,
                authenticationMethod: method
            ),
            proposedCredential: nil,
            previousFailureCount: 0,
            failureResponse: nil,
            error: nil,
            sender: Sender()
        )
    }

    @Test func theCertificateIsShownToTheServerAndNobodyElse() throws {
        let http = try ServerHTTP(urls: urls, certificate: certificate())
        let server = http.answer(to: challenge(host: "remote.example.com"))
        #expect(server.0 == .useCredential)
        #expect(server.1?.identity != nil)
        for other in [
            challenge(host: "elsewhere.example.com"),
            challenge(host: "remote.example.com", port: 8443),
            challenge(host: "remote.example.com", method: NSURLAuthenticationMethodHTTPBasic),
        ] {
            let answer = http.answer(to: other)
            #expect(answer.0 == .performDefaultHandling)
            #expect(answer.1 == nil)
        }
    }

    @Test func aServerWithoutOneIsTalkedToAsAnyOther() {
        let http = ServerHTTP(urls: urls, certificate: nil)
        #expect(http.urlSession === URLSession.shared)
        #expect(http.answer(to: challenge(host: "remote.example.com")).0 == .performDefaultHandling)
    }

    @Test func theSessionAnswersWithTheCertificate() async throws {
        let http = try ServerHTTP(urls: urls, certificate: certificate())
        let delegate = try #require(http.urlSession.delegate)
        let challenge = challenge(host: "remote.example.com")
        let disposition = await withCheckedContinuation { continuation in
            delegate.urlSession?(http.urlSession, didReceive: challenge) { disposition, _ in
                continuation.resume(returning: disposition)
            }
        }
        #expect(disposition == .useCredential)
    }
}
