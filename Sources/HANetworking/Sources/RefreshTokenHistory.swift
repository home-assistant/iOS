import CryptoKit
import Foundation

public struct RefreshTokenHistory {
    static let refusedKey = "refusedRefreshTokenDigests"
    static let acceptedAfterRefusalKey = "refreshTokenDigestsAcceptedAfterRefusal"

    private let prefs: UserDefaults

    public init(prefs: UserDefaults = HANetworkingEnvironment.current.prefs) {
        self.prefs = prefs
    }

    public func recordRefusal(of refreshToken: String, for serverID: String) {
        update(Self.refusedKey) { $0[serverID] = Self.digest(of: refreshToken) }
    }

    public func recordAcceptance(of refreshToken: String, for serverID: String) {
        let digest = Self.digest(of: refreshToken)
        guard digests(Self.refusedKey)[serverID] == digest else { return }
        update(Self.refusedKey) { $0[serverID] = nil }
        update(Self.acceptedAfterRefusalKey) { $0[serverID] = digest }
    }

    public func wasAcceptedAfterRefusal(_ refreshToken: String, for serverID: String) -> Bool {
        !refreshToken.isEmpty && digests(Self.acceptedAfterRefusalKey)[serverID] == Self.digest(of: refreshToken)
    }

    private func digests(_ key: String) -> [String: String] {
        prefs.dictionary(forKey: key) as? [String: String] ?? [:]
    }

    private func update(_ key: String, _ change: (inout [String: String]) -> Void) {
        var values = digests(key)
        change(&values)
        prefs.set(values, forKey: key)
    }

    private static func digest(of refreshToken: String) -> String {
        SHA256.hash(data: Data(refreshToken.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}
