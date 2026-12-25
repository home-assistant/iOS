import Foundation

/// What a TV waiting to be signed in puts in its QR code: where to reach it, and the key to encrypt
/// the sign-in with.
///
/// It is written as a link to the page that gets the app, `home-assistant.io/get-mobile-app`, with the
/// offer after the `#`. A phone that has the app opens it, from the system's camera as from the app's
/// own scanner; one that has not is taken to the App Store. What comes after the `#` stays on the phone:
/// a browser does not send it.
public struct PairingOffer: Equatable, Sendable {
    /// The page the link is to. The app is associated with it, whichever its build.
    private static let page = (scheme: "https", host: "www.home-assistant.io", path: "/get-mobile-app")
    /// What the part after the `#` starts with, which tells it from a plain link to the page.
    private static let fragmentPrefix = "pair-device?"
    /// The version of what the two apps say to each other. One that is not known is refused, rather
    /// than half understood.
    public static let currentVersion = 1

    /// What the TV calls itself, for the person to check it is theirs.
    public let deviceName: String
    /// The TV's addresses on the local network, the likeliest first.
    public let hosts: [String]
    public let port: UInt16
    /// The TV's Curve25519 public key, made for this offer alone.
    public let publicKey: Data
    /// A random value naming this offer. It is mixed into the encryption, so a message made for one
    /// offer cannot be opened by another.
    public let sessionID: Data
    /// Whether the TV can be sent a client certificate. One from before it could does not say so.
    public let takesCertificate: Bool

    private enum Field: String {
        case version = "v"
        case name = "n"
        case host = "h"
        case port = "p"
        case publicKey = "k"
        case sessionID = "s"
        case takesCertificate = "c"
    }

    static let publicKeyLength = 32
    static let sessionIDLength = 16

    public init(
        deviceName: String,
        hosts: [String],
        port: UInt16,
        publicKey: Data,
        sessionID: Data,
        takesCertificate: Bool = false
    ) {
        self.deviceName = deviceName
        self.hosts = hosts
        self.port = port
        self.publicKey = publicKey
        self.sessionID = sessionID
        self.takesCertificate = takesCertificate
    }

    /// Reads the link of a QR code.
    ///
    /// - Throws: ``PairingError/unsupportedVersion`` for a link made by a newer app, and
    ///   ``PairingError/invalidOffer`` for one that is not a pairing link or leads anywhere but the
    ///   local network.
    public init(url: URL) throws {
        guard let query = Self.query(of: url) else {
            throw PairingError.invalidOffer
        }
        var components = URLComponents()
        components.percentEncodedQuery = query
        let items = components.queryItems ?? []
        func values(_ field: Field) -> [String] {
            items.filter { $0.name == field.rawValue }.compactMap(\.value)
        }
        guard let version = values(.version).first.flatMap(Int.init) else {
            throw PairingError.invalidOffer
        }
        guard version == Self.currentVersion else {
            throw PairingError.unsupportedVersion
        }
        // A sign-in is only ever handed over inside the home: a code that leads anywhere else was
        // not made by a TV waiting in the same room.
        let hosts = values(.host).filter(LocalAddress.isLocal)
        guard !hosts.isEmpty,
              let port = values(.port).first.flatMap(UInt16.init), port > 0,
              let publicKey = values(.publicKey).first.flatMap(Data.init(base64URLEncoded:)),
              publicKey.count == Self.publicKeyLength,
              let sessionID = values(.sessionID).first.flatMap(Data.init(base64URLEncoded:)),
              sessionID.count == Self.sessionIDLength else {
            throw PairingError.invalidOffer
        }
        self.init(
            deviceName: values(.name).first ?? "",
            hosts: hosts,
            port: port,
            publicKey: publicKey,
            sessionID: sessionID,
            takesCertificate: values(.takesCertificate).first == "1"
        )
    }

    /// Whether a link is an offer, readable or not, rather than any other link to the app.
    public static func isOffer(_ url: URL) -> Bool {
        query(of: url) != nil
    }

    /// The fields of an offer's link, `nil` for any other link.
    private static func query(of url: URL) -> String? {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              components.scheme?.lowercased() == page.scheme,
              components.host?.lowercased() == page.host,
              [page.path, page.path + "/"].contains(components.path),
              let fragment = components.percentEncodedFragment, fragment.hasPrefix(fragmentPrefix) else {
            return nil
        }
        return String(fragment.dropFirst(fragmentPrefix.count))
    }

    /// The link to put in the QR code.
    public var url: URL? {
        var fields = URLComponents()
        fields.queryItems = [URLQueryItem(name: Field.version.rawValue, value: String(Self.currentVersion))]
            + hosts.map { URLQueryItem(name: Field.host.rawValue, value: $0) }
            + [
                URLQueryItem(name: Field.port.rawValue, value: String(port)),
                URLQueryItem(name: Field.publicKey.rawValue, value: publicKey.base64URLEncodedString()),
                URLQueryItem(name: Field.sessionID.rawValue, value: sessionID.base64URLEncodedString()),
            ]
            + (takesCertificate ? [URLQueryItem(name: Field.takesCertificate.rawValue, value: "1")] : [])
            + [
                URLQueryItem(name: Field.name.rawValue, value: deviceName),
            ]
        var components = URLComponents()
        components.scheme = Self.page.scheme
        components.host = Self.page.host
        components.path = Self.page.path
        components.percentEncodedFragment = fields.percentEncodedQuery.map { Self.fragmentPrefix + $0 }
        return components.url
    }
}
