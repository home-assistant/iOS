@testable import HomeAssistant
@testable import Shared
import XCTest

/// The trust alerts are the only place a person can tell their own certificate from someone else's, so the
/// message has to name the certificate and carry the fingerprint `openssl x509 -fingerprint -sha256` prints.
final class ServerCertificateTrustMessageTests: XCTestCase {
    private let fixtureFingerprint =
        "BA:9B:FF:4D:3A:20:FF:FE:8F:61:A3:25:87:3B:18:EF:B3:8B:25:7B:84:B8:8B:39:A2:4B:69:DB:D0:3A:0D:00"

    func testSummaryDescribesTheServerCertificate() throws {
        let summary = try XCTUnwrap(ServerCertificateSummary(trust: UntrustedServerCertificateFixture.makeTrust()))

        XCTAssertEqual(summary.subject, UntrustedServerCertificateFixture.host)
        // The fixture server sends only its own certificate, so there is no issuer to name.
        XCTAssertNil(summary.issuer)
        XCTAssertEqual(summary.sha256Fingerprint, fixtureFingerprint)
    }

    func testMessageGivesTheReasonThenTheCertificate() {
        let error = UntrustedServerCertificateFixture.makeError()

        let message = ServerCertificateTrustMessage.make(
            reasons: [error],
            trust: UntrustedServerCertificateFixture.makeTrust()
        )

        XCTAssertEqual(message, [
            error.localizedDescription,
            [
                L10n.ServerCertificate.Summary.subject(UntrustedServerCertificateFixture.host),
                L10n.ServerCertificate.Summary.fingerprint(fixtureFingerprint),
            ].joined(separator: "\n"),
        ].joined(separator: "\n\n"))
    }
}
