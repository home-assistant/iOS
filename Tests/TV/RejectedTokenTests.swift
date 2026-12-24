import Foundation
@testable import Shared
import Testing

/// What the TV does when the server turns its access token down, which is how it learns that its
/// session was deleted.
@MainActor
struct RejectedTokenTests {
    private struct Transport: HAAuthTransport {
        let status: Int
        let body: String

        func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            return (Data(body.utf8), response)
        }
    }

    private func server(status: Int, body: String) -> Server {
        let store = HAInMemoryTokenStore()
        store.update {
            $0 = HATokenInfo(accessToken: "old", refreshToken: "refresh", expiration: .distantFuture)
        }
        return Server(
            identifier: .init(rawValue: "tv"),
            info: ServerInfo(name: "Demo", urls: [URL(string: "http://192.168.1.2:8123")!], clientID: "client"),
            tokenStore: store,
            address: ServerAddress(urls: [URL(string: "http://192.168.1.2:8123")!], probe: { _ in true }),
            transport: Transport(status: status, body: body)
        )
    }

    @Test func aDeletedSessionIsOver() async {
        let server = server(status: 400, body: #"{"error":"invalid_grant"}"#)
        var reasons = 0
        server.tokens.onReauthenticationRequired = { _ in reasons += 1 }
        let isRenewed = await server.renewRejectedToken()
        #expect(!isRenewed)
        #expect(reasons == 1)
    }

    @Test func aSessionThatIsStillThereGoesOn() async {
        let server = server(status: 200, body: #"{"access_token":"new","expires_in":1800,"token_type":"Bearer"}"#)
        var reasons = 0
        server.tokens.onReauthenticationRequired = { _ in reasons += 1 }
        let isRenewed = await server.renewRejectedToken()
        #expect(isRenewed)
        #expect(reasons == 0)
        #expect(server.tokens.currentToken?.accessToken == "new")
    }
}
