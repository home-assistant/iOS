import Foundation
@testable import Shared
import Testing

struct ServerSignInTests {
    /// Answers the token request, and remembers where it was sent.
    private final class Transport: HAAuthTransport, @unchecked Sendable {
        let status: Int
        let body: String
        private(set) var requests: [URLRequest] = []

        init(status: Int, body: String) {
            self.status = status
            self.body = body
        }

        func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
            requests.append(request)
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            return (Data(body.utf8), response)
        }
    }

    private let local = URL(string: "http://192.168.1.2:8123")!
    private let remote = URL(string: "https://remote.example.com")!
    private var grant: PairingGrant {
        PairingGrant(serverName: "Demo", serverURLs: [local, remote], authorizationCode: "code", clientID: "client")
    }

    @Test func exchangesTheCodeWhereTheServerAnswers() async throws {
        let transport = Transport(
            status: 200,
            body: #"{"access_token":"a","refresh_token":"r","expires_in":1800,"token_type":"Bearer"}"#
        )
        let remote = remote
        let outcome = await ServerSignIn(transport: transport, probe: { $0 == remote }).signIn(with: grant)
        guard case let .signedIn(info, token) = outcome else {
            Issue.record("not signed in: \(outcome)")
            return
        }
        #expect(info == ServerInfo(name: "Demo", urls: [local, remote], clientID: "client"))
        #expect(token.refreshToken == "r")
        #expect(transport.requests.map { $0.url?.host } == ["remote.example.com"])
        let body = try String(decoding: #require(transport.requests.first?.httpBody), as: UTF8.self)
        #expect(body.contains("code=code"))
        #expect(body.contains("client_id=client"))
    }

    /// The code works once: it is not spent on a server that is not there.
    @Test func keepsTheCodeWhenNothingAnswers() async {
        let transport = Transport(status: 200, body: "")
        let outcome = await ServerSignIn(transport: transport, probe: { _ in false }).signIn(with: grant)
        guard case .failed(.serverUnreachable) = outcome else {
            Issue.record("\(outcome)")
            return
        }
        #expect(transport.requests.isEmpty)
    }

    @Test func saysWhenTheServerRefuses() async {
        let transport = Transport(status: 400, body: #"{"error":"invalid_request"}"#)
        let outcome = await ServerSignIn(transport: transport, probe: { _ in true }).signIn(with: grant)
        guard case .failed(.refused) = outcome else {
            Issue.record("\(outcome)")
            return
        }
    }
}
