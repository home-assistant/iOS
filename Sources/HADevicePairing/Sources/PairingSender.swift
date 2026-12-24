import CryptoKit
import Foundation
import Network

/// The phone's side: hands a sign-in to the TV whose QR code was scanned.
public struct PairingSender: Sendable {
    /// Long enough for the person to answer the system's question about the local network, which the
    /// first connection waits behind.
    private static let connectTimeout: Duration = .seconds(15)
    /// The TV signs in to the server before it answers.
    private static let replyTimeout: Duration = .seconds(45)

    private let offer: PairingOffer
    private let connectTimeout: Duration

    public init(offer: PairingOffer) {
        self.init(offer: offer, connectTimeout: Self.connectTimeout)
    }

    init(offer: PairingOffer, connectTimeout: Duration) {
        self.offer = offer
        self.connectTimeout = connectTimeout
    }

    /// Sends the grant and waits for the TV to have signed in with it, or not.
    ///
    /// - Throws: ``PairingError/unreachable`` when the TV is at none of its addresses, which is what a
    ///   phone on another network finds.
    public func send(_ grant: PairingGrant) async throws -> PairingReply {
        let privateKey = Curve25519.KeyAgreement.PrivateKey()
        let cipher = try PairingCipher(
            privateKey: privateKey,
            peerPublicKey: offer.publicKey,
            sessionID: offer.sessionID
        )
        let envelope = try JSONEncoder().encode(PairingEnvelope(
            version: PairingOffer.currentVersion,
            publicKey: privateKey.publicKey.rawRepresentation,
            sealedGrant: cipher.seal(grant, .toTV)
        ))
        let channel = try await connect()
        defer { channel.close() }
        try await channel.send(envelope)
        return try await cipher.open(
            channel.receive(timeout: Self.replyTimeout),
            as: PairingReply.self,
            .toPhone
        )
    }

    /// Tries the TV's addresses in turn. Nothing has been sent while it does, so trying another
    /// cannot hand the code over twice.
    private func connect() async throws -> PairingChannel {
        guard let port = NWEndpoint.Port(rawValue: offer.port) else {
            throw PairingError.invalidOffer
        }
        for host in offer.hosts {
            let channel = PairingChannel(NWConnection(host: NWEndpoint.Host(host), port: port, using: .tcp))
            do {
                try await channel.open(timeout: connectTimeout)
                return channel
            } catch {
                channel.close()
                try Task.checkCancellation()
            }
        }
        throw PairingError.unreachable
    }
}
