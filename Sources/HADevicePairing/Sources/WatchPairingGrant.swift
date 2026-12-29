import Foundation

/// What the phone hands a watch once it has signed in on its behalf: which of the servers the two share,
/// and an authorization code to exchange there for tokens of the watch's own.
///
/// The code works once, for a few minutes. The phone never sees the tokens it is exchanged for.
public struct WatchPairingGrant: Codable, Equatable, Sendable {
    /// What the phone and the watch both call the server.
    public let serverID: String
    public let serverName: String
    public let authorizationCode: String

    public init(serverID: String, serverName: String, authorizationCode: String) {
        self.serverID = serverID
        self.serverName = serverName
        self.authorizationCode = authorizationCode
    }
}
