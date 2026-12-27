import Foundation
import HAAuthKit
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
struct WatchServerSignInTests {
    private final class Revoked: @unchecked Sendable {
        var tokens: [String] = []
    }

    private let token = TokenInfo(
        accessToken: "watch-access",
        refreshToken: "watch-refresh",
        expiration: .distantFuture
    )

    private func signIn(
        revoked: Revoked = Revoked(),
        exchange: @escaping WatchServerSignIn.Exchange
    ) -> WatchServerSignIn {
        WatchServerSignIn(exchange: exchange, revoke: { token, _ in
            revoked.tokens.append(token.refreshToken)
            throw URLError(.timedOut)
        })
    }

    @Test func theSessionReplacesTheIPhones() async {
        let server = Server.fake()
        #expect(server.info.watchSignIn == .iPhone)
        let outcome = await signIn { code, _ in
            #expect(code == "code")
            return token
        }.signIn(to: server, authorizationCode: "code")
        #expect(outcome == .signedIn)
        #expect(server.info.watchSignIn == .own)
        #expect(server.info.token == token)
    }

    @Test func aRefusalLeavesTheIPhonesSession() async {
        let server = Server.fake()
        let before = server.info
        let outcome = await signIn { _, _ in throw HAAuthError.invalidTokenResponse }
            .signIn(to: server, authorizationCode: "code")
        #expect(outcome == .refused)
        #expect(server.info == before)
    }

    @Test func aServerThatIsAwayIsNotARefusal() async {
        let server = Server.fake()
        let outcome = await signIn { _, _ in throw URLError(.cannotConnectToHost) }
            .signIn(to: server, authorizationCode: "code")
        #expect(outcome == .unreachable)
        #expect(server.info.watchSignIn == .iPhone)
    }

    /// The server is told, and the watch is signed out even when it does not answer.
    @Test func signingOutEndsTheWatchsSession() async {
        let revoked = Revoked()
        let server = Server.fake()
        server.keepWatchSession(token)
        await signIn(revoked: revoked) { _, _ in token }.signOut(of: server)
        #expect(revoked.tokens == ["watch-refresh"])
        #expect(server.info.watchSignIn == .signedOut)
        #expect(server.info.token.refreshToken.isEmpty)
    }

    @Test func theIPhonesSessionIsNeverEnded() async {
        let revoked = Revoked()
        let server = Server.fake()
        await signIn(revoked: revoked) { _, _ in token }.signOut(of: server)
        #expect(revoked.tokens.isEmpty)
    }

    @Test func onlyASessionOfTheWatchsOwnCanEnd() {
        let shared = Server.fake()
        shared.endWatchSession()
        #expect(shared.info.watchSignIn == .iPhone)
        let own = Server.fake()
        own.keepWatchSession(token)
        own.endWatchSession()
        #expect(own.info.watchSignIn == .ended)
    }
}
