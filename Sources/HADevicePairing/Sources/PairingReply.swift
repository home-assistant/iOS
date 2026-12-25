import Foundation

/// How the TV answers a ``PairingGrant``.
public enum PairingReply: String, Codable, Equatable, Sendable {
    /// The TV is signed in.
    case signedIn = "signed_in"
    /// The TV reached none of the server's addresses.
    case serverUnreachable = "server_unreachable"
    /// The server refused the authorization code, which may have expired.
    case refused
    /// The TV could not read the client certificate it was sent, or not keep it.
    case certificateUnusable = "certificate_unusable"
    /// An answer a newer TV app has and this one does not know.
    case unknown

    public init(from decoder: Decoder) throws {
        self = try Self(rawValue: decoder.singleValueContainer().decode(String.self)) ?? .unknown
    }
}
