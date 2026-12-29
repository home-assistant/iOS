import CryptoKit
import Foundation

/// The watch's side: an offer to show, and the only thing that can read what a phone answers it with.
///
/// Unlike a TV's, one offer takes as many grants as there are servers, so that one scan does for all.
public struct WatchPairingReceiver: Sendable {
    /// Signs in with what the phone handed over, and says how that went.
    public typealias Handler = @Sendable (WatchPairingGrant) async throws -> PairingReply

    public let offer: WatchPairingOffer
    private let privateKey: Curve25519.KeyAgreement.PrivateKey

    public init() {
        let privateKey = Curve25519.KeyAgreement.PrivateKey()
        self.privateKey = privateKey
        self.offer = WatchPairingOffer(
            publicKey: privateKey.publicKey.rawRepresentation,
            sessionID: Data((0 ..< PairingOffer.sessionIDLength).map { _ in UInt8.random(in: .min ... .max) })
        )
    }

    /// The encrypted answer to a phone's message.
    ///
    /// - Throws: ``PairingError/invalidMessage`` for one that was not encrypted for this offer, which is
    ///   what a phone sends that scanned the code of another watch. Also whatever `handler` throws.
    public func answer(_ message: Data, with handler: Handler) async throws -> Data {
        guard let envelope = try? JSONDecoder().decode(PairingEnvelope.self, from: message) else {
            throw PairingError.invalidMessage
        }
        guard envelope.version == WatchPairingOffer.currentVersion else {
            throw PairingError.unsupportedVersion
        }
        let cipher = try PairingCipher(
            privateKey: privateKey,
            peerPublicKey: envelope.publicKey,
            sessionID: offer.sessionID
        )
        let grant = try cipher.open(envelope.sealedGrant, as: WatchPairingGrant.self, .toWatch)
        return try await cipher.seal(handler(grant), .watchToPhone)
    }
}
