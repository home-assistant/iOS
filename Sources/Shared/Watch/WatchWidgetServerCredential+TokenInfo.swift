import Foundation

public extension WatchWidgetServerCredential {
    static func tokenRefreshedByWidget(for server: Server, in defaults: UserDefaults?) -> TokenInfo? {
        let current = server.info.token.refreshToken
        return read(from: defaults).first {
            $0.serverId == server.identifier.rawValue && $0.supersedes(refreshToken: current)
        }.map {
            TokenInfo(accessToken: $0.token, refreshToken: $0.refreshToken, expiration: $0.expiration)
        }
    }

    static func keepingTokensRefreshedByWidget(
        _ credentials: [WatchWidgetServerCredential],
        in defaults: UserDefaults?
    ) -> [WatchWidgetServerCredential] {
        let stored = read(from: defaults)
        return credentials.map { credential in
            stored.first {
                $0.serverId == credential.serverId && $0.supersedes(refreshToken: credential.refreshToken)
            } ?? credential
        }
    }
}
