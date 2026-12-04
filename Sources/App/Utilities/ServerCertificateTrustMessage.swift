import Foundation
import Shared

/// The message of the alerts that ask whether to trust a server certificate: why the system turned it
/// down, then which certificate it is, so the person can check it is the one they set up before trusting it.
enum ServerCertificateTrustMessage {
    static func make(reasons: [Error], trust: SecTrust) -> String {
        // swiftformat:disable:next preferKeyPath
        var paragraphs = reasons.map { $0.localizedDescription }
        if let summary = ServerCertificateSummary(trust: trust) {
            var lines = [L10n.ServerCertificate.Summary.subject(summary.subject)]
            if let issuer = summary.issuer {
                lines.append(L10n.ServerCertificate.Summary.issuer(issuer))
            }
            lines.append(L10n.ServerCertificate.Summary.fingerprint(summary.sha256Fingerprint))
            paragraphs.append(lines.joined(separator: "\n"))
        }
        return paragraphs.joined(separator: "\n\n")
    }
}
