import Foundation

public extension WatchWidgetServerCredential {
    static func tokenRefreshedByWidget(for server: Server, in defaults: UserDefaults?) -> TokenInfo? {
        let current = server.info.token.refreshToken
        return read(from: defaults).first {
            $0.serverId == server.identifier.rawValue && $0.appRefreshToken == current && $0.refreshToken != current
        }.map {
            TokenInfo(accessToken: $0.token, refreshToken: $0.refreshToken, expiration: $0.expiration)
        }
    }
}
