import Foundation

/// Keeps a refresh token another process stored when this process saves a server without changing its own.
public final class TokenPreservingServerManagerKeychain: ServerManagerKeychain {
    private let upstream: ServerManagerKeychain
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(upstream: ServerManagerKeychain) {
        self.upstream = upstream
    }

    public func removeAll() throws {
        try upstream.removeAll()
    }

    public func allKeys() -> [String] {
        upstream.allKeys()
    }

    public func getData(_ key: String) throws -> Data? {
        try upstream.getData(key)
    }

    public func set(_ value: Data, key: String) throws {
        try upstream.set(value, key: key)
    }

    public func remove(_ key: String) throws {
        try upstream.remove(key)
    }

    public func setKeepingStoredToken(_ value: Data, key: String) throws {
        try upstream.set(keepingStoredToken(in: value, key: key), key: key)
    }

    private func keepingStoredToken(in value: Data, key: String) -> Data {
        guard let stored = upstream.getServerInfo(key: key, decoder: decoder),
              var pending = try? decoder.decode(ServerInfo.self, from: value),
              !stored.token.refreshToken.isEmpty,
              stored.token.refreshToken != pending.token.refreshToken else {
            return value
        }
        pending.token = stored.token
        return (try? encoder.encode(pending)) ?? value
    }
}
