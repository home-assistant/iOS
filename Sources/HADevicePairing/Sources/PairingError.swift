import Foundation

/// Why a TV could not be signed in with a phone.
public enum PairingError: Error, Equatable {
    /// The QR code is not one a TV made for this, or leads outside the local network.
    case invalidOffer
    /// The QR code or the message was made by a newer version of the app.
    case unsupportedVersion
    /// The TV has no address on a local network to be reached at.
    case noLocalNetwork
    /// The other device could not be reached, or stopped answering.
    case unreachable
    /// What the other device sent could not be read, or was not encrypted for this pairing.
    case invalidMessage
}
