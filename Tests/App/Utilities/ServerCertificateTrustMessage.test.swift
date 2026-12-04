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

    func testMessageNamesTheIssuerWhenTheServerSentItsChain() throws {
        let trust = UntrustedServerCertificateFixture.makeChainedTrust()
        let summary = try XCTUnwrap(ServerCertificateSummary(trust: trust))

        XCTAssertEqual(summary.subject, UntrustedServerCertificateFixture.host)
        XCTAssertEqual(summary.issuer, UntrustedServerCertificateFixture.issuer)
        XCTAssertEqual(
            summary.sha256Fingerprint,
            "B5:F0:9C:DC:55:6F:6E:49:ED:8F:23:E8:56:5B:75:93:32:20:F4:E0:29:6E:8A:13:BA:7E:51:66:62:2B:0A:C7"
        )
        XCTAssertEqual(ServerCertificateTrustMessage.make(reasons: [], trust: trust), [
            L10n.ServerCertificate.Summary.subject(UntrustedServerCertificateFixture.host),
            L10n.ServerCertificate.Summary.issuer(UntrustedServerCertificateFixture.issuer),
            L10n.ServerCertificate.Summary.fingerprint(summary.sha256Fingerprint),
        ].joined(separator: "\n"))
    }
}
