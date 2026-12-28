import Foundation

/// What a watch waiting to be signed in puts in its QR code: the key to encrypt the sign-in with.
///
/// Unlike a TV's ``PairingOffer`` it holds no address, as a watch is reached over its own link to its
/// iPhone. That also keeps the code small enough for the screen of the smallest watch.
public struct WatchPairingOffer: Equatable, Sendable {
    private static let link = PairingLink(kind: "pair-watch")
    public static let currentVersion = 1

    /// The watch's Curve25519 public key, made for this offer alone.
    public let publicKey: Data
    /// A random value naming this offer. It is mixed into the encryption, so a message made for one
    /// offer cannot be opened by another.
    public let sessionID: Data

    private enum Field: String {
        case version = "v"
        case publicKey = "k"
        case sessionID = "s"
    }

    init(publicKey: Data, sessionID: Data) {
        self.publicKey = publicKey
        self.sessionID = sessionID
    }

    /// Reads the link of a QR code.
    ///
    /// - Throws: ``PairingError/unsupportedVersion`` for a link made by a newer app, and
    ///   ``PairingError/invalidOffer`` for one that is not a watch's.
    public init(url: URL) throws {
        guard let items = Self.link.fields(of: url) else {
            throw PairingError.invalidOffer
        }
        func value(_ field: Field) -> String? {
            items.first { $0.name == field.rawValue }?.value
        }
        guard let version = value(.version).flatMap(Int.init) else {
            throw PairingError.invalidOffer
        }
        guard version == Self.currentVersion else {
            throw PairingError.unsupportedVersion
        }
        guard let publicKey = value(.publicKey).flatMap(Data.init(base64URLEncoded:)),
              publicKey.count == PairingOffer.publicKeyLength,
              let sessionID = value(.sessionID).flatMap(Data.init(base64URLEncoded:)),
              sessionID.count == PairingOffer.sessionIDLength else {
            throw PairingError.invalidOffer
        }
        self.init(publicKey: publicKey, sessionID: sessionID)
    }

    /// Whether a link is a watch's offer, readable or not, rather than any other link to the app.
    public static func isOffer(_ url: URL) -> Bool {
        link.fields(of: url) != nil
    }

    /// The link to put in the QR code.
    public var url: URL? {
        Self.link.url(fields: [
            URLQueryItem(name: Field.version.rawValue, value: String(Self.currentVersion)),
            URLQueryItem(name: Field.publicKey.rawValue, value: publicKey.base64URLEncodedString()),
            URLQueryItem(name: Field.sessionID.rawValue, value: sessionID.base64URLEncodedString()),
        ])
    }
}
