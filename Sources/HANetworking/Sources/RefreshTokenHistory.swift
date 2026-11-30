import CryptoKit
import Foundation

public struct RefreshTokenHistory {
    private let prefs: UserDefaults

    public init(prefs: UserDefaults = HANetworkingEnvironment.current.prefs) {
        self.prefs = prefs
    }

    public func recordRefusal(of refreshToken: String, for serverID: String) {
        prefs.set(Self.digest(of: refreshToken), forKey: Self.refusedKey(for: serverID))
    }

    public func recordAcceptance(
        of sentRefreshToken: String,
        storing storedRefreshToken: String,
        for serverID: String
    ) {
        let refused = prefs.string(forKey: Self.refusedKey(for: serverID))
        guard refused == Self.digest(of: sentRefreshToken) else { return }
        prefs.removeObject(forKey: Self.refusedKey(for: serverID))
        prefs.set(Self.digest(of: storedRefreshToken), forKey: Self.acceptedAfterRefusalKey(for: serverID))
    }

    public func wasAcceptedAfterRefusal(_ refreshToken: String, for serverID: String) -> Bool {
        !refreshToken.isEmpty
            && prefs.string(forKey: Self.acceptedAfterRefusalKey(for: serverID)) == Self.digest(of: refreshToken)
    }

    private static func refusedKey(for serverID: String) -> String {
        "refusedRefreshTokenDigest.\(serverID)"
    }

    private static func acceptedAfterRefusalKey(for serverID: String) -> String {
        "refreshTokenDigestAcceptedAfterRefusal.\(serverID)"
    }

    private static func digest(of refreshToken: String) -> String {
        SHA256.hash(data: Data(refreshToken.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}
