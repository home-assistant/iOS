import Foundation

/// What the watch-widget extension authenticates with at a server: the watch app's own session.
public struct WatchWidgetSession: Equatable, Sendable {
    public let serverId: String
    /// Long-lived, and the same for as long as the watch stays signed in.
    public let refreshToken: String
    /// Nil when none is valid, and one has to be asked for with the refresh token.
    public let accessToken: String?
    /// When `accessToken` ends.
    public let expiration: Date?
}
