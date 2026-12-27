import Foundation

public extension Server {
    /// Keeps a session of the watch's own, in place of the iPhone's if it still had that.
    func keepWatchSession(_ token: TokenInfo) {
        update { info in
            info.token = token
            info.setSetting(value: ServerTokenOwner.watch, for: .tokenOwner)
        }
    }

    /// Lets go of a session of the watch's own that the server no longer takes. One that is the iPhone's
    /// is left alone: the next sync brings a new token for it.
    func endWatchSession() {
        update { info in
            guard info.watchSignIn == .own else { return }
            info.token = ServerInfo.mirrorPlaceholderToken
        }
    }

    /// Forgets the session because the person signed out, which is no reason to ask for a new one.
    func signOutWatch() {
        update { info in
            info.token = ServerInfo.mirrorPlaceholderToken
            info.setSetting(value: ServerTokenOwner.iPhone, for: .tokenOwner)
        }
    }
}
