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

    /// Signing in again leaves no session behind that nobody uses. The iPhone's is not the watch's to end.
    @Test(arguments: [true, false])
    func signingInAgainEndsTheSessionBefore(hasOwn: Bool) async {
        let revoked = Revoked()
        let server = Server.fake()
        if hasOwn {
            server.keepWatchSession(token)
        }
        let new = TokenInfo(accessToken: "new-access", refreshToken: "new-refresh", expiration: .distantFuture)
        let outcome = await signIn(revoked: revoked) { _, _ in new }
            .signIn(to: server, authorizationCode: "code")
        #expect(outcome == .signedIn)
        #expect(server.info.token == new)
        #expect(revoked.tokens == (hasOwn ? ["watch-refresh"] : []))
    }

    @Test func aRefusalLeavesTheIPhonesSession() async {
        let server = Server.fake()
        let before = server.info
        let outcome = await signIn { _, _ in throw HAAuthError.serverError(
            statusCode: 400,
            errorCode: "invalid_request",
            error: nil
        ) }
        .signIn(to: server, authorizationCode: "code")
        #expect(outcome == .refused)
        #expect(server.info == before)
    }

    @Test(arguments: [
        URLError(.cannotConnectToHost) as any Error,
        HAAuthError.serverError(statusCode: 503, errorCode: nil, error: "Restarting"),
        HAAuthError.emptyResponse(statusCode: 502),
    ])
    func aServerThatIsAwayIsNotARefusal(error: any Error) async {
        let server = Server.fake()
        let outcome = await signIn { _, _ in throw error }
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

    @Test func theIPhoneIsToldOfEveryServer() {
        let own = Server.fake(identifier: "own")
        own.keepWatchSession(token)
        let states = [own, Server.fake(identifier: "shared")].watchSignInStates
        #expect(states == ["own": "own", "shared": "iphone"])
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
