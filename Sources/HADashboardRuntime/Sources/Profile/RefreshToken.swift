import Foundation

/// One of the user's refresh tokens, as `auth/refresh_tokens` lists them: a session someone
/// signed in to, or a long-lived access token.
public struct RefreshToken: Equatable, Hashable, Identifiable, Sendable {
    public let id: String
    public let clientId: String
    public let clientName: String?
    public let type: RefreshTokenType
    public let createdAt: Date?
    /// `nil` when it never expires.
    public let expiresAt: Date?
    public let lastUsedAt: Date?
    public let lastUsedIP: String?
    /// Whether it is the token the asking session runs on, which cannot be deleted from here.
    public let isCurrent: Bool

    public init(
        id: String,
        clientId: String,
        clientName: String? = nil,
        type: RefreshTokenType = .normal,
        createdAt: Date? = nil,
        expiresAt: Date? = nil,
        lastUsedAt: Date? = nil,
        lastUsedIP: String? = nil,
        isCurrent: Bool = false
    ) {
        self.id = id
        self.clientId = clientId
        self.clientName = clientName
        self.type = type
        self.createdAt = createdAt
        self.expiresAt = expiresAt
        self.lastUsedAt = lastUsedAt
        self.lastUsedIP = lastUsedIP
        self.isCurrent = isCurrent
    }

    /// Reads one token of the server's answer. `nil` without an id.
    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            clientId: value["client_id"]?.stringValue ?? "",
            clientName: value["client_name"]?.stringValue,
            type: value["type"]?.stringValue.map(RefreshTokenType.init(serverValue:)) ?? .unknown,
            createdAt: value["created_at"]?.stringValue.flatMap(Self.date),
            expiresAt: value["expire_at"]?.stringValue.flatMap(Self.date),
            lastUsedAt: value["last_used_at"]?.stringValue.flatMap(Self.date),
            lastUsedIP: value["last_used_ip"]?.stringValue,
            isCurrent: value["is_current"]?.boolValue ?? false
        )
    }

    public var client: RefreshTokenClient {
        RefreshTokenClient(clientId: clientId)
    }

    /// The tokens of the server's answer.
    public static func list(from value: HADashboardValue?) -> [RefreshToken] {
        (value?.arrayValue ?? []).compactMap(RefreshToken.init(value:))
    }

    /// The sessions, the one used most recently first and the ones never used last, as the
    /// refresh tokens card lists them.
    public static func sessions(_ tokens: [RefreshToken]) -> [RefreshToken] {
        let sessions = tokens.filter { $0.type == .normal }
        // A stable sort, as the browser's: tokens used at the same moment keep the server's order.
        return sessions.enumerated().sorted { first, second in
            let one = first.element.lastUsedAt ?? .distantPast
            let two = second.element.lastUsedAt ?? .distantPast
            return one == two ? first.offset < second.offset : one > two
        }.map(\.element)
    }

    /// The long-lived access tokens, the newest first: the server lists them oldest first.
    public static func accessTokens(_ tokens: [RefreshToken]) -> [RefreshToken] {
        tokens.filter { $0.type == .longLivedAccessToken }.reversed()
    }

    /// The server's ISO dates, with or without fractions of a second.
    private static func date(_ text: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: text) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: text)
    }
}
