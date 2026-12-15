@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// Exchanging the login's authorization code for tokens, against a listener on the loopback
/// interface that answers like Home Assistant's token endpoint.
struct OnboardingAuthTokenExchangeTests {
    private func connectionInfo(port: UInt16) throws -> ConnectionInfo {
        var info = ServerInfo.fake().connection
        try info.set(address: #require(URL(string: "http://127.0.0.1:\(port)")), for: .external)
        return info
    }

    @Test func exchangesTheCodeForTokens() async throws {
        let body = #"{"access_token":"access-1","refresh_token":"refresh-1","expires_in":1800,"token_type":"Bearer"}"#
        let server = try CannedHTTPResponseServer(
            response: CannedHTTPResponseServer.httpResponse(status: "200 OK", body: body)
        )
        defer { server.stop() }
        let portValue = await server.waitForPort()
        var info = try connectionInfo(port: #require(portValue))

        let token = try await OnboardingAuthTokenExchangeImpl().tokenInfo(code: "auth-code", connectionInfo: &info)

        #expect(token.accessToken == "access-1")
        #expect(token.refreshToken == "refresh-1")
    }

    /// A server set up for mutual TLS only answers a client that presents its certificate, so the
    /// exchange has to present the one onboarding imported. The keychain entry is keyed by the
    /// certificate, which other suites import too.
    @Test(.sharedState) func exchangesTheCodeWithAServerThatAsksForTheClientCertificate() async throws {
        let body = #"{"access_token":"access-2","refresh_token":"refresh-2","expires_in":1800,"token_type":"Bearer"}"#
        let server = try ClientCertificateRequestingTLSServer(
            response: CannedHTTPResponseServer.httpResponse(status: "200 OK", body: body)
        )
        defer { server.stop() }
        let portValue = await server.waitForPort()
        let port = try #require(portValue)
        let baseURL = try #require(URL(string: "https://127.0.0.1:\(port)"))

        // The server's certificate is self-signed, so the user would have been asked to trust it.
        var serverTrust: SecTrust?
        try SecTrustCreateWithCertificates(
            ClientCertificateRequestingTLSServer.certificate(),
            SecPolicyCreateSSL(true, "127.0.0.1" as CFString),
            &serverTrust
        )
        let trust = try #require(serverTrust)
        _ = SecTrustEvaluateWithError(trust, nil)
        var exceptions = SecurityExceptions()
        exceptions.add(for: trust)

        let certificate = try ClientCertificateManager.shared.importP12(
            data: ClientCertificateFixture.data,
            password: ClientCertificateFixture.password,
            identifier: UUID().uuidString
        )
        defer { try? ClientCertificateManager.shared.delete(certificate: certificate) }

        // The way signing in again to a server that has a certificate asks for it.
        let token = try await AuthenticationAPI.fetchToken(
            authorizationCode: "auth-code",
            baseURL: baseURL,
            exceptions: exceptions,
            clientCertificate: certificate
        ).asyncValue()

        #expect(token.accessToken == "access-2")
        #expect(token.refreshToken == "refresh-2")
        #expect(server.presentedClientCertificates == [ClientCertificateFixture.displayName])
    }

    @Test func aRefusedExchangeFails() async throws {
        let server = try CannedHTTPResponseServer(
            response: CannedHTTPResponseServer.httpResponse(
                status: "400 Bad Request",
                body: #"{"error":"invalid_grant"}"#
            )
        )
        defer { server.stop() }
        let portValue = await server.waitForPort()
        var info = try connectionInfo(port: #require(portValue))

        await #expect(throws: (any Error).self) {
            try await OnboardingAuthTokenExchangeImpl().tokenInfo(code: "expired-code", connectionInfo: &info)
        }
    }
}
