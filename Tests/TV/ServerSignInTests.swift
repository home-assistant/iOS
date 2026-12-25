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
        guard case let .signedIn(info, token, certificate) = outcome else {
            Issue.record("not signed in: \(outcome)")
            return
        }
        #expect(info == ServerInfo(name: "Demo", urls: [local, remote], clientID: "client"))
        #expect(token.refreshToken == "r")
        #expect(certificate == nil)
        #expect(transport.requests.map { $0.url?.host } == ["remote.example.com"])
        let body = try String(decoding: #require(transport.requests.first?.httpBody), as: UTF8.self)
        #expect(body.contains("code=code"))
        #expect(body.contains("client_id=client"))
    }

    private func grant(certificate: PairingCertificate) -> PairingGrant {
        PairingGrant(
            serverName: "Demo",
            serverURLs: [remote],
            authorizationCode: "code",
            clientID: "client",
            certificate: certificate
        )
    }

    @Test func keepsTheClientCertificateItWasHanded() async throws {
        let transport = Transport(
            status: 200,
            body: #"{"access_token":"a","refresh_token":"r","expires_in":1800,"token_type":"Bearer"}"#
        )
        let handed = PairingCertificate(
            pkcs12: ClientCertificateFixtures.oneP12,
            password: ClientCertificateFixtures.password
        )
        let outcome = await ServerSignIn(transport: transport, probe: { _ in true })
            .signIn(with: grant(certificate: handed))
        guard case let .signedIn(_, _, certificate) = outcome else {
            Issue.record("not signed in: \(outcome)")
            return
        }
        let expected = try HAClientCertificate(pkcs12: handed.pkcs12, password: handed.password)
        #expect(certificate == expected)
    }

    /// Answers in the place of a server, in the sessions it is given to.
    private final class Server: URLProtocol {
        static let paths = Paths()

        final class Paths: @unchecked Sendable {
            private let lock = NSLock()
            private var asked: [String] = []
            var all: [String] { lock.withLock { asked } }
            func add(_ path: String) { lock.withLock { asked.append(path) } }
        }

        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
        override func startLoading() {
            guard let url = request.url, let response = HTTPURLResponse(
                url: url,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            ) else {
                return
            }
            Self.paths.add(url.path)
            let body = #"{"access_token":"a","refresh_token":"r","expires_in":1800,"token_type":"Bearer"}"#
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data(body.utf8))
            client?.urlProtocolDidFinishLoading(self)
        }

        override func stopLoading() {}
    }

    /// Looking for the server and asking for the tokens both go over what shows the certificate.
    @Test func theCertificateIsThereForAllThatIsAsked() async throws {
        let certificate = try HAClientCertificate(
            pkcs12: ClientCertificateFixtures.oneP12,
            password: ClientCertificateFixtures.password
        )
        let signIn = ServerSignIn(makeHTTP: { urls, handed in
            let configuration = URLSessionConfiguration.ephemeral
            configuration.protocolClasses = [Server.self]
            return ServerHTTP(
                urls: urls,
                certificate: handed == certificate ? handed : nil,
                configuration: configuration
            )
        })
        let outcome = await signIn.signIn(with: grant(certificate: PairingCertificate(
            pkcs12: ClientCertificateFixtures.oneP12,
            password: ClientCertificateFixtures.password
        )))
        guard case .signedIn = outcome else {
            Issue.record("not signed in: \(outcome)")
            return
        }
        #expect(Server.paths.all == ["/manifest.json", "/auth/token"])
    }

    /// The code is not spent when the server could not be reached with it anyway.
    @Test func saysWhenTheClientCertificateCannotBeRead() async {
        let transport = Transport(status: 200, body: "")
        let handed = PairingCertificate(pkcs12: ClientCertificateFixtures.oneP12, password: "wrong")
        let outcome = await ServerSignIn(transport: transport, probe: { _ in true })
            .signIn(with: grant(certificate: handed))
        guard case .failed(.certificateUnusable) = outcome else {
            Issue.record("\(outcome)")
            return
        }
        #expect(transport.requests.isEmpty)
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
