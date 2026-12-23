import Foundation

/// The phone's message as it travels: its half of the key in the clear, and the grant encrypted.
struct PairingEnvelope: Codable, Equatable {
    let version: Int
    let publicKey: Data
    let sealedGrant: Data
}
