@testable import HomeAssistant
@testable import Shared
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
