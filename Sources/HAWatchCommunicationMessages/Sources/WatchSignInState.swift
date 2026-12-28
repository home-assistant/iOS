import Foundation

/// How a watch is signed in to a server. Raw values cross the wire (`WatchContext.signIn`), so never
/// repurpose them.
public enum WatchSignInState: String, Codable, CaseIterable {
    /// With a session of its own.
    case own
    /// With the iPhone's session, as every watch was before it had its own.
    case iPhone = "iphone"
    /// Its own session was ended elsewhere, from the Home Assistant profile for one.
    case ended
    /// Not at all: the server is new to the watch, or the person signed out on it.
    case signedOut = "signed_out"
    case unknown

    public init(from decoder: Decoder) throws {
        self = try Self(rawValue: decoder.singleValueContainer().decode(String.self)) ?? .unknown
    }
}
