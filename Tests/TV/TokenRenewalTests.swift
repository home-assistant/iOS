import Foundation
import HAKit
@testable import Shared
import Testing

/// Where the TV asks for a new access token, and how the connection learns what came of it.
@MainActor
struct TokenRenewalTests {
    private final class Transport: HAAuthTransport, @unchecked Sendable {
        private let lock = NSLock()
        private var asked: [URL] = []
        private let error: Error?

        init(error: Error? = nil) {
            self.error = error
        }

        var hosts: [String?] {
            lock.withLock { asked.map { $0.host() } }
        }

        func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
            lock.withLock { asked.append(request.url!) }
            if let error {
                throw error
            }
            let body = #"{"access_token":"new","expires_in":1800,"token_type":"Bearer"}"#
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (Data(body.utf8), response)
        }
    }

    private let local = URL(string: "http://192.168.1.2:8123")!
    private let remote = URL(string: "https://remote.example.com")!

    private func server(transport: Transport) -> Server {
        let remote = remote
        let store = HAInMemoryTokenStore()
        store.update {
            $0 = HATokenInfo(accessToken: "old", refreshToken: "refresh", expiration: .distantPast)
        }
        return Server(
            identifier: .init(rawValue: "tv"),
            info: ServerInfo(name: "Demo", urls: [local, remote], clientID: "client"),
            tokenStore: store,
            address: ServerAddress(urls: [local, remote], probe: { $0 == remote }),
            transport: transport
        )
    }

    /// Nothing looked for the server yet when the token is asked for.
    @Test func asksAtTheAddressThatAnswers() async throws {
        let transport = Transport()
        let token = try await server(transport: transport).tokens.validToken()
        #expect(token.accessToken == "new")
        #expect(transport.hosts == ["remote.example.com"])
    }

    /// The connection stops the app when it is told anywhere else.
    @Test func tellsTheConnectionOnTheMainThread() async {
        for transport in [Transport(), Transport(error: URLError(.timedOut))] {
            let server = server(transport: transport)
            let isMainThread = await withCheckedContinuation { continuation in
                server.connection.configuration.fetchAuthToken { _ in
                    continuation.resume(returning: Thread.isMainThread)
                }
            }
            #expect(isMainThread)
        }
    }
}
