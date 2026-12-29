import CryptoKit
import Foundation

/// The phone's side: hands a sign-in to the watch whose QR code was scanned.
public struct WatchPairingSender: Sendable {
    /// Takes a message to the watch and brings its answer back.
    public typealias Exchange = @Sendable (Data) async throws -> Data

    private let offer: WatchPairingOffer

    public init(offer: WatchPairingOffer) {
        self.offer = offer
    }

    /// Sends the grant and waits for the watch to have signed in with it, or not.
    public func send(_ grant: WatchPairingGrant, over exchange: Exchange) async throws -> PairingReply {
        let privateKey = Curve25519.KeyAgreement.PrivateKey()
        let cipher = try PairingCipher(
            privateKey: privateKey,
            peerPublicKey: offer.publicKey,
            sessionID: offer.sessionID
        )
        let message = try JSONEncoder().encode(PairingEnvelope(
            version: WatchPairingOffer.currentVersion,
            publicKey: privateKey.publicKey.rawRepresentation,
            sealedGrant: cipher.seal(grant, .toWatch)
        ))
        return try await cipher.open(exchange(message), as: PairingReply.self, .watchToPhone)
    }
}
