import Foundation
import HAKit
import HAKit_Mocks
import OHHTTPStubs
import OHHTTPStubsSwift
import PromiseKit
@testable import Shared
import XCTest

class TokenManagerRevocationTests: XCTestCase {
    private var stubDescriptor: HTTPStubsDescriptor?
    private let recorder = RevocationRecorder()

    override func tearDown() {
        if let stubDescriptor {
            HTTPStubs.removeStub(stubDescriptor)
        }
        stubDescriptor = nil
        super.tearDown()
    }

    func testRevocationSendsTheRefreshToken() async throws {
        stubRevocation()
        let server = Server.fake()
        let tokenManager = TokenManager(server: server)

        _ = try await tokenManager.revokeToken().asyncValue(timeout: 10)

        XCTAssertEqual(recorder.requestCount, 1)
        XCTAssertEqual(recorder.lastField("action"), "revoke")
        XCTAssertEqual(recorder.lastField("token"), server.info.token.refreshToken)
    }

    func testRevocationWithoutARefreshTokenSendsNothing() async throws {
        stubRevocation()
        let server = Server.fake(update: { info in
            info.token = .init(accessToken: "", refreshToken: "", expiration: .distantPast)
        })
        let tokenManager = TokenManager(server: server)

        _ = try await tokenManager.revokeToken().asyncValue(timeout: 10)

        XCTAssertEqual(recorder.requestCount, 0)
    }

    /// Logging out revokes the refresh token, and with it every access token minted from it, so the
    /// stored token must never be handed out again — the app would otherwise keep signing requests
    /// with it while the user logs back in, which the server logs as invalid auth.
    func testRevokedTokenIsNotProvidedAgain() {
        let server = Server.fake(update: { info in
            info.connection.set(address: nil, for: .external)
        })
        let tokenManager = TokenManager(server: server)
        let revokedToken = server.info.token.accessToken

        tokenManager.handleTokenRevoked()

        let settled = expectation(description: "bearerToken settled")
        tokenManager.bearerToken.done { token, _ in
            XCTAssertNotEqual(token, revokedToken)
            settled.fulfill()
        }.catch { _ in
            // Refresh failing (no reachable server in tests) is the acceptable outcome; what matters
            // is that the revoked token was not fulfilled.
            settled.fulfill()
        }

        wait(for: [settled], timeout: 5)
    }

    /// The refresh token is cleared so the revocation reaches the processes that read the store fresh,
    /// but the access token stays: clearing both is what the keychain-mirror placeholder is, and it
    /// would send the app to the recovered-server import flow at launch instead of the logged-out state.
    func testRevocationForgetsTheRefreshTokenWithoutLookingLikeAMirrorRestore() {
        let server = Server.fake()
        let tokenManager = TokenManager(server: server)
        let token = server.info.token

        tokenManager.handleTokenRevoked()

        XCTAssertEqual(server.info.token.accessToken, token.accessToken)
        XCTAssertEqual(server.info.token.refreshToken, "")
        XCTAssertEqual(server.info.token.expiration, .distantPast)
        XCTAssertFalse(server.info.requiresReauthenticationAfterMirrorRestore)
    }

    func testEndingTheSessionDisconnectsBeforeRevoking() {
        stubRevocation()
        let api = HomeAssistantAPI(server: .fake())
        let connection = HAMockConnection()
        api.connection = connection
        connection.setState(.connecting)
        let refreshToken = api.server.info.token.refreshToken

        let ended = expectation(description: "session ended")
        api.endSession().ensure { ended.fulfill() }.cauterize()
        XCTAssertEqual(connection.state, .disconnected(reason: .disconnected))
        wait(for: [ended], timeout: 10)

        XCTAssertEqual(recorder.lastField("token"), refreshToken)
        XCTAssertEqual(api.server.info.token.refreshToken, "")
    }

    private func stubRevocation() {
        stubDescriptor = stub(condition: { $0.url?.path == "/auth/token" }, response: { [recorder] request in
            recorder.record(body: request.ohhttpStubs_httpBody)
            return HTTPStubsResponse(data: Data(), statusCode: 200, headers: nil)
        })
    }

    private final class RevocationRecorder: @unchecked Sendable {
        private let lock = NSLock()
        private var bodies: [Data?] = []

        var requestCount: Int {
            lock.lock()
            defer { lock.unlock() }
            return bodies.count
        }

        func record(body: Data?) {
            lock.lock()
            defer { lock.unlock() }
            bodies.append(body)
        }

        func lastField(_ name: String) -> String? {
            lock.lock()
            defer { lock.unlock() }
            guard let body = bodies.last ?? nil, let form = String(data: body, encoding: .utf8) else {
                return nil
            }
            return URLComponents(string: "?" + form)?.queryItems?.first(where: { $0.name == name })?.value
        }
    }
}
