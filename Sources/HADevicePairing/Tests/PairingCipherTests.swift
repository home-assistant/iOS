import CryptoKit
import Foundation
@testable import HADevicePairing
import Testing

struct PairingCipherTests {
    private let tv = Curve25519.KeyAgreement.PrivateKey()
    private let phone = Curve25519.KeyAgreement.PrivateKey()
    private let session = Data(repeating: 7, count: 16)

    private func cipher(
        _ own: Curve25519.KeyAgreement.PrivateKey,
        _ peer: Curve25519.KeyAgreement.PrivateKey,
        session: Data? = nil
    ) throws -> PairingCipher {
        try PairingCipher(
            privateKey: own,
            peerPublicKey: peer.publicKey.rawRepresentation,
            sessionID: session ?? self.session
        )
    }

    @Test func theOtherSideReadsIt() throws {
        let sealed = try cipher(phone, tv).seal(PairingReply.refused, .toPhone)
        let opened = try cipher(tv, phone).open(sealed, as: PairingReply.self, .toPhone)
        #expect(opened == .refused)
    }

    @Test func anotherKeyDoesNot() throws {
        let sealed = try cipher(phone, tv).seal(PairingReply.signedIn, .toTV)
        let stranger = try cipher(Curve25519.KeyAgreement.PrivateKey(), phone)
        #expect(throws: PairingError.invalidMessage) {
            try stranger.open(sealed, as: PairingReply.self, .toTV)
        }
    }

    @Test func anotherOfferDoesNot() throws {
        let sealed = try cipher(phone, tv).seal(PairingReply.signedIn, .toTV)
        let other = try cipher(tv, phone, session: Data(repeating: 8, count: 16))
        #expect(throws: PairingError.invalidMessage) {
            try other.open(sealed, as: PairingReply.self, .toTV)
        }
    }

    @Test func aMessageCannotBeSentBackAsItsAnswer() throws {
        let sealed = try cipher(phone, tv).seal(PairingReply.signedIn, .toTV)
        let reader = try cipher(phone, tv)
        #expect(throws: PairingError.invalidMessage) {
            try reader.open(sealed, as: PairingReply.self, .toPhone)
        }
    }

    @Test func anAnswerFromANewerAppIsUnknown() throws {
        let sealed = try cipher(tv, phone).seal("needs_coffee", .toPhone)
        let opened = try cipher(phone, tv).open(sealed, as: PairingReply.self, .toPhone)
        #expect(opened == .unknown)
    }
}
