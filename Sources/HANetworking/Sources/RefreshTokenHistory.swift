import CryptoKit
import Foundation

/// Detects a server address that two different Home Assistant systems answer, from how they treat this
/// device's refresh token. A refresh token exists on only the system that issued it, and once that system
/// refuses it (`invalid_grant`) it is gone there for good. So a token is flagged as answered by another
/// server when:
/// - it is refused, and a later refresh with it is accepted again; or
/// - it is refused within `quickRefusalWindow` of being issued by a login or accepted by a refresh.
///
/// Only `invalid_grant` counts as a refusal, so a proxy's 403 or a network error never flags a token.
/// The flag belongs to the token it was raised for, so logging in again starts clean. Tokens are kept
/// only as SHA-256 digests, under keys of their own for each server.
public struct RefreshTokenHistory {
    static let quickRefusalWindow: TimeInterval = 60

    private let prefs: UserDefaults

    public init(prefs: UserDefaults = HANetworkingEnvironment.current.prefs) {
        self.prefs = prefs
    }

    public func recordIssue(of refreshToken: String, for serverID: String) {
        let lastAccepted: [String: Any] = [
            "digest": Self.digest(of: refreshToken),
            "date": HANetworkingEnvironment.current.date().timeIntervalSince1970,
        ]
        prefs.set(lastAccepted, forKey: Self.lastAcceptedKey(for: serverID))
    }

    public func recordRefusal(of refreshToken: String, for serverID: String) {
        let digest = Self.digest(of: refreshToken)
        if let lastAccepted = prefs.dictionary(forKey: Self.lastAcceptedKey(for: serverID)),
           lastAccepted["digest"] as? String == digest,
           let date = lastAccepted["date"] as? TimeInterval,
           HANetworkingEnvironment.current.date().timeIntervalSince1970 - date <= Self.quickRefusalWindow {
            prefs.set(digest, forKey: Self.answeredByAnotherServerKey(for: serverID))
            return
        }
        prefs.set(digest, forKey: Self.refusedKey(for: serverID))
    }

    public func recordAcceptance(
        of sentRefreshToken: String,
        storing storedRefreshToken: String,
        for serverID: String
    ) {
        recordIssue(of: storedRefreshToken, for: serverID)
        let refused = prefs.string(forKey: Self.refusedKey(for: serverID))
        guard refused == Self.digest(of: sentRefreshToken) else { return }
        prefs.removeObject(forKey: Self.refusedKey(for: serverID))
        prefs.set(Self.digest(of: storedRefreshToken), forKey: Self.answeredByAnotherServerKey(for: serverID))
    }

    public func isAnsweredByAnotherServer(_ refreshToken: String, for serverID: String) -> Bool {
        !refreshToken.isEmpty
            && prefs.string(forKey: Self.answeredByAnotherServerKey(for: serverID)) == Self.digest(of: refreshToken)
    }

    private static func refusedKey(for serverID: String) -> String {
        "refusedRefreshTokenDigest.\(serverID)"
    }

    private static func lastAcceptedKey(for serverID: String) -> String {
        "lastAcceptedRefreshToken.\(serverID)"
    }

    private static func answeredByAnotherServerKey(for serverID: String) -> String {
        "refreshTokenDigestAnsweredByAnotherServer.\(serverID)"
    }

    private static func digest(of refreshToken: String) -> String {
        SHA256.hash(data: Data(refreshToken.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}
