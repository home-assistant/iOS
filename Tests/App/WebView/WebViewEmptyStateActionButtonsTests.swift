@testable import HomeAssistant
import Shared
import XCTest

@MainActor
final class WebViewEmptyStateActionButtonsTests: XCTestCase {
    func testCertificateStylesRunTheCertificateAction() {
        for style in [
            WebViewEmptyStateStyle.serverCertificateUntrusted,
            .clientCertificateRequired,
            .clientCertificateRejected,
        ] {
            var imported = false
            var retried = false
            var reauthenticated = false
            let sut = WebViewEmptyStateActionButtons(
                style: style,
                availableReauthURLTypes: [.external],
                retryAction: { retried = true },
                settingsAction: {},
                errorDetailsAction: {},
                reauthAction: { _ in reauthenticated = true },
                certificateAction: { imported = true }
            )

            sut.performPrimaryAction()

            XCTAssertTrue(imported, "expected \(style) to run the certificate action")
            XCTAssertFalse(retried)
            XCTAssertFalse(reauthenticated)
        }
    }

    func testAnsweredByAnotherServerReauthenticates() {
        var reauthenticated = false
        let sut = WebViewEmptyStateActionButtons(
            style: .answeredByAnotherServer,
            availableReauthURLTypes: [.external],
            retryAction: {},
            settingsAction: {},
            errorDetailsAction: {},
            reauthAction: { _ in reauthenticated = true },
            certificateAction: {}
        )

        sut.performPrimaryAction()

        XCTAssertTrue(reauthenticated)
    }

    /// Surfaces that show the certificate styles without wiring an import (previews, the recovered-server
    /// screen) get a primary button that does nothing rather than one that retries or re-authenticates.
    func testClientCertificateStylesWithoutAnImportActionDoNothing() {
        var retried = false
        var reauthenticated = false
        let sut = WebViewEmptyStateActionButtons(
            style: .clientCertificateRequired,
            availableReauthURLTypes: [.external],
            retryAction: { retried = true },
            settingsAction: {},
            errorDetailsAction: {},
            reauthAction: { _ in reauthenticated = true }
        )

        sut.performPrimaryAction()

        XCTAssertFalse(retried)
        XCTAssertFalse(reauthenticated)
    }

    func testDisconnectedStyleRetriesWithoutNeedingAnImportAction() {
        var retried = false
        let sut = WebViewEmptyStateActionButtons(
            style: .disconnected,
            availableReauthURLTypes: [],
            retryAction: { retried = true },
            settingsAction: {},
            errorDetailsAction: {},
            reauthAction: { _ in }
        )

        sut.performPrimaryAction()

        XCTAssertTrue(retried)
    }
}
