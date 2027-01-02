import Foundation

/// The watch app's sessions, for the watch-widget extension to fetch complication values with.
///
/// The refresh token is read from the app's own Keychain entry each time and never copied, so signing in,
/// signing out and a session that ended count from the next read.
public struct WatchWidgetSessionStore {
    /// Keychain service for the access tokens the extension asked for, by server identifier.
    public static let accessTokenService = "io.home-assistant.watch-widget-access-tokens"
    /// A token this close to its end is not used, as it could lapse on the way.
    private static let expirationMargin: TimeInterval = 60

    private let keychain: KeychainItemStore
    private let now: () -> Date

    public init(keychain: KeychainItemStore = .live, now: @escaping () -> Date = Date.init) {
        self.keychain = keychain
        self.now = now
    }

    /// The session with a server, or nil when the watch is not signed in to it.
    public func session(forServerId serverId: String) -> WatchWidgetSession? {
        guard let data = keychain.read(ServerKeychainRecord.service, serverId),
              let token = try? JSONDecoder().decode(ServerKeychainRecord.self, from: data).tokenInfo,
              !token.refreshToken.isEmpty else {
            return nil
        }

        let own = accessToken(forServerId: serverId, refreshToken: token.refreshToken)
        let earliestEnd = max(own.rejectedExpiration, now().addingTimeInterval(Self.expirationMargin))
        let valid = [(token.accessToken, token.expiration), (own.accessToken, own.expiration)]
            .filter { $0.1 > earliestEnd }
            .max { $0.1 < $1.1 }
        return WatchWidgetSession(
            serverId: serverId,
            refreshToken: token.refreshToken,
            accessToken: valid?.0,
            expiration: valid?.1
        )
    }

    /// Keeps an access token that was asked for with the session's refresh token, and returns the session
    /// with it.
    public func keep(
        accessToken: String,
        expiration: Date,
        for session: WatchWidgetSession
    ) -> WatchWidgetSession {
        var own = self.accessToken(forServerId: session.serverId, refreshToken: session.refreshToken)
        own.accessToken = accessToken
        own.expiration = expiration
        write(own, forServerId: session.serverId)
        return WatchWidgetSession(
            serverId: session.serverId,
            refreshToken: session.refreshToken,
            accessToken: accessToken,
            expiration: expiration
        )
    }

    /// Call when the server answered HTTP 401 to the session's access token though it should still be valid
    /// (server restored from a backup, clock skew). It is not sent again: each time counts as a failed login,
    /// and enough of them get the watch banned.
    public func reject(_ session: WatchWidgetSession) {
        guard let expiration = session.expiration else { return }
        var own = accessToken(forServerId: session.serverId, refreshToken: session.refreshToken)
        own.rejectedExpiration = max(own.rejectedExpiration, expiration)
        write(own, forServerId: session.serverId)
    }

    /// Removes what the extension kept for a server the watch no longer shows or is signed in to.
    public func forget(serverId: String) {
        keychain.remove(Self.accessTokenService, serverId)
    }

    private func accessToken(forServerId serverId: String, refreshToken: String) -> WatchWidgetAccessToken {
        let sessionID = WatchWidgetAccessToken.sessionID(refreshToken: refreshToken)
        guard let data = keychain.read(Self.accessTokenService, serverId),
              let own = try? JSONDecoder().decode(WatchWidgetAccessToken.self, from: data),
              own.sessionID == sessionID else {
            return WatchWidgetAccessToken(sessionID: sessionID)
        }
        return own
    }

    private func write(_ own: WatchWidgetAccessToken, forServerId serverId: String) {
        if let data = try? JSONEncoder().encode(own) {
            keychain.write(data, Self.accessTokenService, serverId)
        }
    }
}
