import Foundation

/// What the phone hands the TV once it has signed in on its behalf: a server, and an authorization
/// code to exchange there for tokens.
///
/// The code works once, for a few minutes. The tokens it is exchanged for are the TV's own, listed
/// among the user's sessions and revoked on their own, and the phone never sees them.
public struct PairingGrant: Codable, Equatable, Sendable {
    /// What the server is called.
    public let serverName: String
    /// The addresses the server is reached at, in the order to try them.
    public let serverURLs: [URL]
    public let authorizationCode: String
    /// The client the code was issued to. The server only takes it, and the tokens that come of it,
    /// from the same one.
    public let clientID: String

    public init(serverName: String, serverURLs: [URL], authorizationCode: String, clientID: String) {
        self.serverName = serverName
        self.serverURLs = serverURLs
        self.authorizationCode = authorizationCode
        self.clientID = clientID
    }
}
