import Foundation

public extension ServerInfo {
    /// How this watch is signed in to the server. Only means something on a watch.
    var watchSignIn: WatchSignInState {
        let hasSession = !token.refreshToken.isEmpty
        switch setting(for: .tokenOwner) {
        case .watch: return hasSession ? .own : .ended
        case .iPhone: return hasSession ? .iPhone : .signedOut
        }
    }
}
