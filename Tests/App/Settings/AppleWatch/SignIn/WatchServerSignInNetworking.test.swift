import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The watch's sign-in and sign-out against a listener on the loopback interface that answers like Home
/// Assistant does.
@Suite(.sharedState)
struct WatchServerSignInNetworkingTests {
    private func withServer(
        status: String,
        body: String,
        _ run: (Server) async throws -> Void
    ) async throws {
        let listener = try CannedHTTPResponseServer(
            response: CannedHTTPResponseServer.httpResponse(status: status, body: body)
        )
        defer { listener.stop() }
        let portValue = await listener.waitForPort()
        let port = try #require(portValue)
        try await run(.fake { info in
            info.connection.set(address: URL(string: "http://127.0.0.1:\(port)"), for: .external)
        })
    }

    @Test func signsInAndOut() async throws {
        let body = #"{"access_token":"access-1","refresh_token":"refresh-1","expires_in":1800,"token_type":"Bearer"}"#
        try await withServer(status: "200 OK", body: body) { server in
            let signIn = WatchServerSignIn()
            let outcome = await signIn.signIn(to: server, authorizationCode: "code")
            #expect(outcome == .signedIn)
            #expect(server.info.watchSignIn == .own)
            #expect(server.info.token.refreshToken == "refresh-1")

            await signIn.signOut(of: server)
            #expect(server.info.watchSignIn == .signedOut)
        }
    }

    @Test func aCodeThatExpiredIsRefused() async throws {
        try await withServer(status: "400 Bad Request", body: #"{"error":"invalid_request"}"#) { server in
            let outcome = await WatchServerSignIn().signIn(to: server, authorizationCode: "code")
            #expect(outcome == .refused)
            #expect(server.info.watchSignIn == .iPhone)
        }
    }

    @Test func tokenRequestsGoOutTheWayTheOthersDo() async throws {
        try await withServer(status: "200 OK", body: "{}") { server in
            let url = try #require(server.info.connection.address(for: .external))
            let request = URLRequest(url: url.appendingPathComponent("auth/token"))
            let (_, response) = try await WatchAuthTransport(server: server, isDirectAllowed: true).data(for: request)
            #expect(response.statusCode == 200)
            // Only a watch has an iPhone to pass it on.
            await #expect(throws: ServerConnectionError.self) {
                try await WatchAuthTransport(server: server, isDirectAllowed: false).data(for: request)
            }
        }
    }
}
