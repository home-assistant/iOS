import Foundation
@testable import Shared
import Testing

/// What a watch makes of the servers its iPhone sends, whose tokens are the iPhone's.
struct ServerInfoRestoredTests {
    private func info(token: String, refresh: String = "phone", expiresIn seconds: TimeInterval = 600) -> ServerInfo {
        with(ServerInfo.fake()) {
            $0.token = TokenInfo(
                accessToken: token,
                refreshToken: refresh,
                expiration: Date(timeIntervalSince1970: 1_000_000 + seconds)
            )
        }
    }

    private func own(token: String, expiresIn seconds: TimeInterval = 600) -> ServerInfo {
        with(info(token: token, refresh: "watch", expiresIn: seconds)) {
            $0.setSetting(value: ServerTokenOwner.watch, for: .tokenOwner)
        }
    }

    @Test func aWatchThatSharesTheSessionTakesItsNewerToken() {
        let restored = info(token: "new", expiresIn: 1200).restored(over: info(token: "old"))
        #expect(restored.token.accessToken == "new")
        #expect(restored.watchSignIn == .iPhone)
    }

    @Test func aWatchThatSharesTheSessionKeepsATokenThatIsNewer() {
        let restored = info(token: "old").restored(over: info(token: "new", expiresIn: 1200))
        #expect(restored.token.accessToken == "new")
    }

    /// Even when the iPhone's is good for longer.
    @Test func aSessionOfTheWatchsOwnIsKept() {
        var sent = info(token: "phone", expiresIn: 99999)
        sent.remoteName = "Renamed"
        let restored = sent.restored(over: own(token: "watch"))
        #expect(restored.token.accessToken == "watch")
        #expect(restored.token.refreshToken == "watch")
        #expect(restored.watchSignIn == .own)
        #expect(restored.remoteName == "Renamed")
    }

    @Test func aSessionThatEndedIsNotReplacedByTheIPhones() {
        let ended = with(own(token: "watch")) { $0.token = ServerInfo.mirrorPlaceholderToken }
        #expect(ended.watchSignIn == .ended)
        let restored = info(token: "phone").restored(over: ended)
        #expect(restored.watchSignIn == .ended)
        #expect(restored.token.accessToken.isEmpty)
    }

    @Test func aServerThatWasNeverSignedInToStaysSo() {
        let new = info(token: "phone").withoutSession
        #expect(new.watchSignIn == .signedOut)
        #expect(new.token.accessToken.isEmpty)
        let restored = info(token: "phone", expiresIn: 99999).restored(over: new)
        #expect(restored.watchSignIn == .signedOut)
        #expect(restored.token.accessToken.isEmpty)
    }

    /// The iPhone compares what it sends with what it sent.
    @Test func aSharedServerGetsNoSettingOfItsOwn() {
        let sent = info(token: "a")
        #expect(sent.restored(over: sent) == sent)
    }
}
