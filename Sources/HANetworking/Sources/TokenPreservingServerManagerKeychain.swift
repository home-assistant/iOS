import Foundation
import HAKit

/// Keeps a refresh token another process stored when this process saves a server it read before that.
public final class TokenPreservingServerManagerKeychain: ServerManagerKeychain {
    private let upstream: ServerManagerKeychain
    private let lastSeen = HAProtected<[String: Data]>(value: [:])
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(upstream: ServerManagerKeychain) {
        self.upstream = upstream
    }

    public func removeAll() throws {
        lastSeen.mutate { $0 = [:] }
        try upstream.removeAll()
    }

    public func allKeys() -> [String] {
        upstream.allKeys()
    }

    public func getData(_ key: String) throws -> Data? {
        let data = try upstream.getData(key)
        lastSeen.mutate { $0[key] = data }
        return data
    }

    public func set(_ value: Data, key: String) throws {
        let merged = keepingTokenStoredElsewhere(in: value, key: key)
        try upstream.set(merged, key: key)
        lastSeen.mutate { $0[key] = merged }
    }

    public func remove(_ key: String) throws {
        lastSeen.mutate { $0[key] = nil }
        try upstream.remove(key)
    }

    private func keepingTokenStoredElsewhere(in value: Data, key: String) -> Data {
        guard let known = lastSeen.read({ $0[key] }).flatMap(serverInfo(from:)),
              let stored = (try? upstream.getData(key)).flatMap(serverInfo(from:)),
              var pending = serverInfo(from: value),
              pending.token.refreshToken == known.token.refreshToken,
              stored.token.refreshToken != known.token.refreshToken,
              !stored.token.refreshToken.isEmpty else {
            return value
        }
        pending.token = stored.token
        return (try? encoder.encode(pending)) ?? value
    }

    private func serverInfo(from data: Data) -> ServerInfo? {
        try? decoder.decode(ServerInfo.self, from: data)
    }
}
