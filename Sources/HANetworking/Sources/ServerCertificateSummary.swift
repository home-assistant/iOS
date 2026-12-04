import CryptoKit
import Foundation
import Security

/// What a person needs to recognize a server certificate before trusting it: who it was issued to, who
/// issued it, and a fingerprint to compare with the one on the server.
public struct ServerCertificateSummary: Equatable {
    /// The server certificate's subject, usually its host name.
    public let subject: String
    /// The subject of the certificate that signed it, when the server sent its chain; `nil` when it sent
    /// only its own certificate.
    public let issuer: String?
    /// SHA-256 of the server certificate, as colon-separated uppercase hex (the format `openssl x509
    /// -fingerprint -sha256` prints).
    public let sha256Fingerprint: String

    public init?(trust: SecTrust) {
        guard let chain = SecTrustCopyCertificateChain(trust) as? [SecCertificate],
              let leaf = chain.first else {
            return nil
        }
        let data = SecCertificateCopyData(leaf) as Data
        self.subject = SecCertificateCopySubjectSummary(leaf) as String? ?? ""
        self.issuer = chain.dropFirst().first.flatMap { SecCertificateCopySubjectSummary($0) as String? }
        self.sha256Fingerprint = SHA256.hash(data: data)
            .map { String(format: "%02X", $0) }
            .joined(separator: ":")
    }
}
