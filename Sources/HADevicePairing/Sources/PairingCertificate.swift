import Foundation

/// The client certificate a server asks for (mTLS), as the PKCS#12 file the user imported on the phone, with
/// the password that opens it.
///
/// It holds a private key. It only ever travels in a ``PairingGrant``, encrypted for the TV whose code was
/// scanned.
public struct PairingCertificate: Codable, Equatable, Sendable {
    public let pkcs12: Data
    public let password: String

    public init(pkcs12: Data, password: String) {
        self.pkcs12 = pkcs12
        self.password = password
    }
}

extension PairingCertificate: CustomStringConvertible, CustomDebugStringConvertible {
    /// Neither the key nor the password ends up in a log.
    public var description: String { "PairingCertificate(\(pkcs12.count) bytes)" }
    public var debugDescription: String { description }
}
