@testable import HomeAssistant
import Shared
import XCTest

final class WebViewEmptyStateStyleTests: XCTestCase {
    func testClientCertificateStylesComeFromTheIssue() {
        XCTAssertEqual(WebViewEmptyStateStyle(clientCertificateIssue: .required), .clientCertificateRequired)
        XCTAssertEqual(WebViewEmptyStateStyle(clientCertificateIssue: .rejected), .clientCertificateRejected)
    }

    func testClientCertificateRequiredCopyAndLayout() {
        let style = WebViewEmptyStateStyle.clientCertificateRequired

        XCTAssertEqual(style.title, L10n.WebView.EmptyState.ClientCertificate.Required.title)
        assertClientCertificateLayout(of: style)
    }

    func testClientCertificateRejectedCopyAndLayout() {
        let style = WebViewEmptyStateStyle.clientCertificateRejected

        XCTAssertEqual(style.title, L10n.WebView.EmptyState.ClientCertificate.Rejected.title)
        assertClientCertificateLayout(of: style)
    }

    func testUntrustedServerCertificateCopyAndLayout() {
        let style = WebViewEmptyStateStyle.serverCertificateUntrusted

        XCTAssertEqual(style.title, L10n.WebView.EmptyState.ServerCertificate.Untrusted.title)
        XCTAssertEqual(style.body, "")
        XCTAssertEqual(style.primaryButtonTitle, L10n.WebView.EmptyState.ServerCertificate.Untrusted.trustButton)
        XCTAssertEqual(style.leadingHeaderAccessory, .settings)
        XCTAssertFalse(style.showsSecondarySettingsButton)
        XCTAssertTrue(style.primaryActionRequiresAttention)
    }

    func testAnsweredByAnotherServerExplainsAndReauthenticates() {
        let style = WebViewEmptyStateStyle.answeredByAnotherServer

        XCTAssertEqual(style.title, L10n.WebView.EmptyState.AnsweredByAnotherServer.title)
        XCTAssertEqual(style.body, L10n.WebView.EmptyState.AnsweredByAnotherServer.body)
        XCTAssertNil(style.complementaryMessage)
        XCTAssertEqual(style.primaryButtonTitle, L10n.WebView.EmptyState.reauthenticateButton)
        XCTAssertEqual(style.secondaryButtonTitle, L10n.WebView.EmptyState.openSettingsButton)
        XCTAssertEqual(style.urlPickerTitle, L10n.WebView.EmptyState.reauthenticateButton)
        XCTAssertEqual(style.leadingHeaderAccessory, .settings)
        XCTAssertEqual(style.trailingHeaderAccessory, .none)
        XCTAssertFalse(style.showsSecondarySettingsButton)
        XCTAssertTrue(style.primaryActionRequiresAttention)
        XCTAssertTrue(style.showsServerPicker)
    }

    func testOtherStylesAreNotClientCertificateIssues() {
        for style in [
            WebViewEmptyStateStyle.disconnected,
            .inFlight,
            .unauthenticated,
            .answeredByAnotherServer,
            .loggedOut,
            .recoveredServerNeedingReauthentication,
            .serverCertificateUntrusted,
        ] {
            XCTAssertFalse(style.isClientCertificateIssue, "expected \(style) not to be a certificate issue")
        }
    }

    /// Both certificate styles share the re-authentication layout: settings in the header, a single
    /// warning-colored import action, and server-specific body copy that the message view builds.
    private func assertClientCertificateLayout(
        of style: WebViewEmptyStateStyle,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertTrue(style.isClientCertificateIssue, file: file, line: line)
        XCTAssertEqual(style.body, "", file: file, line: line)
        XCTAssertNil(style.complementaryMessage, file: file, line: line)
        XCTAssertEqual(
            style.primaryButtonTitle,
            L10n.WebView.EmptyState.ClientCertificate.importButton,
            file: file,
            line: line
        )
        XCTAssertEqual(style.secondaryButtonTitle, L10n.WebView.EmptyState.openSettingsButton, file: file, line: line)
        XCTAssertEqual(style.urlPickerTitle, L10n.WebView.EmptyState.reauthenticateButton, file: file, line: line)
        XCTAssertEqual(
            style.leadingHeaderAccessory,
            WebViewEmptyStateStyle.HeaderAccessory.settings,
            file: file,
            line: line
        )
        XCTAssertEqual(
            style.trailingHeaderAccessory,
            WebViewEmptyStateStyle.HeaderAccessory.none,
            file: file,
            line: line
        )
        XCTAssertFalse(style.showsSecondarySettingsButton, file: file, line: line)
        XCTAssertTrue(style.primaryActionRequiresAttention, file: file, line: line)
        XCTAssertTrue(style.showsServerPicker, file: file, line: line)
    }
}
