import Foundation

public enum WatchServerTokens {
    private static let syncedDigestsKey = "syncedRefreshTokenDigests"

    private struct Entry: Codable {
        let token: TokenInfo
        let replaces: String
    }

    public static func rememberSynced(_ snapshot: Data, in defaults: UserDefaults) {
        guard let servers = try? JSONDecoder().decode([String: ServerInfo].self, from: snapshot) else { return }
        defaults.set(servers.mapValues(\.token.refreshTokenDigest), forKey: syncedDigestsKey)
    }

    public static func encoded(for servers: [Server], in defaults: UserDefaults) -> Data? {
        let synced = defaults.dictionary(forKey: syncedDigestsKey) as? [String: String] ?? [:]
        let refreshed = servers.reduce(into: [String: Entry]()) { entries, server in
            let token = server.info.token
            guard let replaces = synced[server.identifier.rawValue], !token.refreshToken.isEmpty,
                  replaces != token.refreshTokenDigest else { return }
            entries[server.identifier.rawValue] = Entry(token: token, replaces: replaces)
        }
        return refreshed.isEmpty ? nil : try? JSONEncoder().encode(refreshed)
    }

    public static func adopt(_ data: Data, in servers: ServerManager) {
        guard let entries = try? JSONDecoder().decode([String: Entry].self, from: data) else { return }
        for (identifier, entry) in entries {
            guard let server = servers.server(forServerIdentifier: identifier), !entry.token.refreshToken.isEmpty,
                  server.info.token.refreshTokenDigest == entry.replaces else { continue }
            server.update { $0.token = entry.token }
        }
    }
}
