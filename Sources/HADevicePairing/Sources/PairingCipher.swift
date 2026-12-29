import CryptoKit
import Foundation

/// Encrypts what the two devices say to each other, with a key only the two of them can work out:
/// Curve25519 between the key of the TV or watch, read off its screen, and one the phone makes for the
/// occasion.
///
/// Reading that key off the screen is what tells the phone it is talking to that device and nobody in
/// between.
struct PairingCipher {
    /// Which way a message goes. Each way has a key of its own, so that a message cannot be sent back
    /// to whoever wrote it as if it were an answer.
    enum Direction: String {
        case toTV = "home-assistant-pairing-to-tv"
        case toPhone = "home-assistant-pairing-to-phone"
        case toWatch = "home-assistant-pairing-to-watch"
        case watchToPhone = "home-assistant-pairing-watch-to-phone"
    }

    private let secret: SharedSecret
    private let sessionID: Data

    init(privateKey: Curve25519.KeyAgreement.PrivateKey, peerPublicKey: Data, sessionID: Data) throws {
        do {
            let peer = try Curve25519.KeyAgreement.PublicKey(rawRepresentation: peerPublicKey)
            self.secret = try privateKey.sharedSecretFromKeyAgreement(with: peer)
        } catch {
            throw PairingError.invalidMessage
        }
        self.sessionID = sessionID
    }

    func seal(_ message: some Encodable, _ direction: Direction) throws -> Data {
        try ChaChaPoly.seal(JSONEncoder().encode(message), using: key(direction)).combined
    }

    func open<Message: Decodable>(_ data: Data, as type: Message.Type, _ direction: Direction) throws -> Message {
        do {
            let box = try ChaChaPoly.SealedBox(combined: data)
            return try JSONDecoder().decode(type, from: ChaChaPoly.open(box, using: key(direction)))
        } catch {
            throw PairingError.invalidMessage
        }
    }

    private func key(_ direction: Direction) -> SymmetricKey {
        secret.hkdfDerivedSymmetricKey(
            using: SHA256.self,
            salt: sessionID,
            sharedInfo: Data(direction.rawValue.utf8),
            outputByteCount: 32
        )
    }
}
