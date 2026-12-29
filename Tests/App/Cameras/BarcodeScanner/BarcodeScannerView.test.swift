@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SnapshotTesting
import SwiftUI
import Testing

/// The scanner screen: title and description over the dimmed camera, the square the code is aimed
/// at, the flashlight button, and the optional way out to another option. The simulator has no
/// camera, so the camera behind it stays black; camera access is answered as denied up front so the
/// screen never asks for it.
///
/// `.sharedState`: closing the scanner reports to the scene's web view controller, which is
/// process-wide.
@Suite(.sharedState)
@MainActor
struct BarcodeScannerViewTests {
    private func scanner(alternativeOptionLabel: String? = nil) -> BarcodeScannerView {
        let view = BarcodeScannerView(
            title: "Scan QR code",
            description: "Find the code on your device",
            alternativeOptionLabel: alternativeOptionLabel,
            incomingMessageId: 3
        )
        view.cameraDataModel.camera.authorizationStatus = { .denied }
        return view
    }

    @Test func rendersTheScanner() {
        assertLightDarkSnapshots(of: scanner(alternativeOptionLabel: "Enter code manually"))
    }

    /// An iPhone Duo's outer display, with the bars down its right side.
    @Test func rendersTheScannerBesideAVerticalBar() {
        assertLightDarkSnapshots(
            of: scanner().safeAreaInset(edge: .trailing, spacing: 0) {
                Color.clear.frame(width: 84)
            },
            drawHierarchyInKeyWindow: false,
            layout: .fixed(width: 466, height: 678)
        )
    }

    private func withScreen(
        alternativeOptionLabel: String?,
        _ body: (SwiftUIScreenDriver, MockWebViewExternalMessageHandler) async throws -> Void
    ) async throws {
        let controller = IdleWebViewController.make()
        let handler = MockWebViewExternalMessageHandler()
        controller.webViewExternalMessageHandler = handler
        Current.sceneManager.setWebViewController(controller)

        let driver = await SwiftUIScreenDriver.show(
            scanner(alternativeOptionLabel: alternativeOptionLabel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }
        try await body(driver, handler)
    }

    @Test func theAlternativeOptionEndsScanningWithItsReason() async throws {
        try await withScreen(alternativeOptionLabel: "Enter code manually") { driver, handler in
            await #expect(driver.tapButton(titled: "Enter code manually"))
            await #expect(driver.waitUntil { handler.sendExternalBusMessage != nil })
            #expect(handler.sendExternalBusMessage?.ID == 3)
            #expect(handler.sendExternalBusMessage?.Payload?["reason"] as? String == "alternative_options")
        }
    }

    @Test func closingEndsScanningAsCanceled() async throws {
        try await withScreen(alternativeOptionLabel: nil) { driver, handler in
            let labels = await driver.accessibilityLabels()
            #expect(!labels.contains("Enter code manually"))
            await driver.tapBarButton(0)
            await #expect(driver.waitUntil { handler.sendExternalBusMessage != nil })
            #expect(handler.sendExternalBusMessage?.Payload?["reason"] as? String == "canceled")
        }
    }
}
