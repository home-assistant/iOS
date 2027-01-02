import Foundation

/// The tokens in a server's Keychain entry, for a process that can't link HANetworking to read all of it.
///
/// Only ever read: the app keeps the entry in memory and writes it whole, so a change made elsewhere would be
/// lost, or undo one of the app's. The names are those of `ServerInfo`, which encodes the entry.
public struct ServerKeychainRecord: Decodable {
    /// Keychain service the app keeps its servers under, by server identifier.
    public static let service = "io.home-assistant.servers"

    public struct Token: Decodable {
        public let accessToken: String
        public let refreshToken: String
        public let expiration: Date
    }

    public let tokenInfo: Token
}
