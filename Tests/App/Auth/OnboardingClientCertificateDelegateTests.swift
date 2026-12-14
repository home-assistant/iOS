import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The challenges the token exchange answers when the server being onboarded asks for a client
/// certificate: the one onboarding imported is presented, and everything else is left to Alamofire.
///
/// Shared state: the keychain entry of an imported certificate is keyed by the certificate, which
/// other suites import and delete too.
@Suite(.sharedState)
struct OnboardingClientCertificateDelegateTests {
    private final class ChallengeSender: NSObject, URLAuthenticationChallengeSender {
        func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
        func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
        func cancel(_ challenge: URLAuthenticationChallenge) {}
    }

    private func challenge(method: String) -> URLAuthenticationChallenge {
        URLAuthenticationChallenge(
            protectionSpace: URLProtectionSpace(
                host: "127.0.0.1",
                port: 9,
                protocol: NSURLProtectionSpaceHTTPS,
                realm: nil,
                authenticationMethod: method
            ),
            proposedCredential: nil,
            previousFailureCount: 0,
            failureResponse: nil,
            error: nil,
            sender: ChallengeSender()
        )
    }

    private func answer(
        to method: String,
        presenting certificate: ClientCertificate
    ) throws -> (disposition: URLSession.AuthChallengeDisposition?, credential: URLCredential?) {
        let delegate = OnboardingClientCertificateDelegate(certificate: certificate)
        let task = try URLSession.shared.dataTask(with: #require(URL(string: "https://127.0.0.1:9/auth/token")))
        var answer: (URLSession.AuthChallengeDisposition?, URLCredential?) = (nil, nil)
        delegate.urlSession(URLSession.shared, task: task, didReceive: challenge(method: method)) {
            answer = ($0, $1)
        }
        return answer
    }

    @Test func theCertificateFromTheKeychainIsPresented() throws {
        let certificate = try ClientCertificateManager.shared.importP12(
            data: ClientCertificateFixture.data,
            password: ClientCertificateFixture.password,
            identifier: UUID().uuidString
        )
        defer { try? ClientCertificateManager.shared.delete(certificate: certificate) }

        let answer = try answer(to: NSURLAuthenticationMethodClientCertificate, presenting: certificate)

        #expect(answer.disposition == .useCredential)
        #expect(answer.credential?.identity != nil)
    }

    /// Without the identity there is nothing to present, so the challenge gets whatever the session
    /// would have done on its own.
    @Test func aCertificateMissingFromTheKeychainIsLeftToTheDefaultHandling() throws {
        let missing = ClientCertificate(keychainIdentifier: "missing-\(UUID().uuidString)", displayName: "Missing")

        let answer = try answer(to: NSURLAuthenticationMethodClientCertificate, presenting: missing)

        #expect(answer.disposition == .performDefaultHandling)
        #expect(answer.credential == nil)
    }

    @Test func otherChallengesAreNotAnsweredWithTheCertificate() throws {
        let missing = ClientCertificate(keychainIdentifier: "missing-\(UUID().uuidString)", displayName: "Missing")

        let answer = try answer(to: NSURLAuthenticationMethodHTTPBasic, presenting: missing)

        #expect(answer.disposition == .performDefaultHandling)
        #expect(answer.credential == nil)
    }
}
