import Foundation

public extension ServerInfo {
    /// Whether this watch has a session with the server, its own or the iPhone's.
    var hasWatchSession: Bool {
        !token.refreshToken.isEmpty
    }

    /// How this watch is signed in to the server. Only means something on a watch.
    var watchSignIn: WatchSignInState {
        let hasSession = hasWatchSession
        switch setting(for: .tokenOwner) {
        case .watch: return hasSession ? .own : .ended
        case .iPhone: return hasSession ? .iPhone : .signedOut
        }
    }
}
