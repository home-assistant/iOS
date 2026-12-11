import Foundation

public enum WatchServerTokens {
    private static let lineagesKey = "refreshTokenLineages"
    private static let lineageLimit = 16

    private struct Entry: Codable {
        let token: TokenInfo
        let replaces: [String]
    }

    public static func rememberSynced(_ snapshot: Data, for servers: [Server], in defaults: UserDefaults) {
        guard let synced = try? JSONDecoder().decode([String: ServerInfo].self, from: snapshot) else { return }
        var lineages = lineages(in: defaults).filter { synced[$0.key] != nil }
        for server in servers {
            guard let token = synced[server.identifier.rawValue]?.token,
                  token.refreshToken == server.info.token.refreshToken else { continue }
            lineages[server.identifier.rawValue] = [token.refreshTokenDigest]
        }
        defaults.set(lineages, forKey: lineagesKey)
    }

    public static func encoded(for servers: [Server], in defaults: UserDefaults) -> Data? {
        var lineages = lineages(in: defaults)
        let refreshed = servers.reduce(into: [String: Entry]()) { entries, server in
            let token = server.info.token
            guard !token.refreshToken.isEmpty else { return }
            var lineage = lineages[server.identifier.rawValue] ?? []
            if lineage.last != token.refreshTokenDigest {
                lineage = Array((lineage + [token.refreshTokenDigest]).suffix(lineageLimit))
            }
            lineages[server.identifier.rawValue] = lineage
            guard lineage.count > 1 else { return }
            entries[server.identifier.rawValue] = Entry(token: token, replaces: Array(lineage.dropLast()))
        }
        defaults.set(lineages, forKey: lineagesKey)
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        return refreshed.isEmpty ? nil : try? encoder.encode(refreshed)
    }

    public static func adopt(_ data: Data, in servers: ServerManager) {
        guard let entries = try? JSONDecoder().decode([String: Entry].self, from: data) else { return }
        for (identifier, entry) in entries where !entry.token.refreshToken.isEmpty {
            guard let server = servers.server(forServerIdentifier: identifier) else { continue }
            server.adoptStoredToken()
            server.replaceToken(with: entry.token) { entry.replaces.contains($0.refreshTokenDigest) }
        }
    }

    private static func lineages(in defaults: UserDefaults) -> [String: [String]] {
        defaults.dictionary(forKey: lineagesKey) as? [String: [String]] ?? [:]
    }
}
