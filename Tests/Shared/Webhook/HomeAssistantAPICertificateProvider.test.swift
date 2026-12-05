import Foundation
import HAKit
@testable import Shared
import Testing

/// The certificate provider behind `makeCertificateAwareURLSession`, driven through the session's
/// delegate the way the URL Loading System calls it: a client certificate request, and a server trust
/// evaluation against the server's security exceptions. The test bundle has no Keychain, so a
/// configured client certificate can never be read and the challenge is cancelled.
struct HomeAssistantAPICertificateProviderTests {
    private final class Steps: @unchecked Sendable {
        private let lock = NSLock()
        private var values: [String] = []

        func append(_ step: String) {
            lock.lock()
            values.append(step)
            lock.unlock()
        }

        var all: [String] {
            lock.lock()
            defer { lock.unlock() }
            return values
        }
    }

    private struct Outcome {
        var disposition: URLSession.AuthChallengeDisposition
        var credential: URLCredential?
    }

    private func makeServer(
        clientCertificate: ClientCertificate? = nil,
        trusting trust: SecTrust? = nil
    ) -> Server {
        Server.fake { info in
            info.connection.clientCertificate = clientCertificate
            var exceptions = SecurityExceptions()
            if let trust {
                exceptions.add(for: trust)
            }
            info.connection.securityExceptions = exceptions
        }
    }

    private func answer(
        _ challenge: URLAuthenticationChallenge,
        server: Server,
        steps: Steps
    ) throws -> Outcome {
        let session = HomeAssistantAPI.makeCertificateAwareURLSession(server: server, onStep: steps.append)
        defer { session.invalidateAndCancel() }
        let delegate = try #require(session.delegate as? HAURLSessionDelegate)

        var outcome: Outcome?
        delegate.urlSession(session, didReceive: challenge) { disposition, credential in
            outcome = Outcome(disposition: disposition, credential: credential)
        }
        return try #require(outcome)
    }

    private func clientCertificateChallenge() -> URLAuthenticationChallenge {
        URLAuthenticationChallenge(
            protectionSpace: URLProtectionSpace(
                host: "UnitTest.Example.com",
                port: 443,
                protocol: NSURLProtectionSpaceHTTPS,
                realm: nil,
                authenticationMethod: NSURLAuthenticationMethodClientCertificate
            ),
            proposedCredential: nil,
            previousFailureCount: 0,
            failureResponse: nil,
            error: nil,
            sender: FailingURLAuthenticationChallengeSender()
        )
    }

    @Test func clientCertificateRequestWithoutOneConfiguredFallsBackToDefaultHandling() throws {
        let steps = Steps()
        let outcome = try answer(clientCertificateChallenge(), server: makeServer(), steps: steps)

        #expect(outcome.disposition == .performDefaultHandling)
        #expect(outcome.credential == nil)
        #expect(steps.all.isEmpty)
    }

    @Test func clientCertificateThatCannotBeReadCancelsTheChallenge() throws {
        let steps = Steps()
        let certificate = ClientCertificate(
            keychainIdentifier: "com.ha-ios.mtls.identity.missing-\(UUID().uuidString)",
            displayName: "Missing"
        )
        let outcome = try answer(
            clientCertificateChallenge(),
            server: makeServer(clientCertificate: certificate),
            steps: steps
        )

        #expect(outcome.disposition == .cancelAuthenticationChallenge)
        #expect(outcome.credential == nil)
        #expect(steps.all.count == 2)
        #expect(steps.all.first?.contains("reading it from the Keychain") == true)
        #expect(steps.all.last?.hasPrefix("TLS: client certificate unavailable") == true)
    }

    @Test func serverTrustCoveredByAnExceptionIsAccepted() throws {
        let trust = try SecTrust.unitTestDotExampleDotCom1
        let steps = Steps()
        let outcome = try answer(trust.authenticationChallenge(), server: makeServer(trusting: trust), steps: steps)

        #expect(outcome.disposition == .useCredential)
        #expect(outcome.credential != nil)
        #expect(steps.all == [
            "TLS: evaluating server trust for UnitTest.Example.com…",
            "TLS: server trust accepted",
        ])
    }

    @Test func serverTrustWithoutAnExceptionIsRejected() throws {
        let trust = try SecTrust.unitTestDotExampleDotCom2
        let steps = Steps()
        let outcome = try answer(trust.authenticationChallenge(), server: makeServer(), steps: steps)

        #expect(outcome.disposition == .rejectProtectionSpace)
        #expect(outcome.credential == nil)
        #expect(steps.all.count == 2)
        #expect(steps.all.last?.hasPrefix("TLS: server trust rejected") == true)
    }
}
