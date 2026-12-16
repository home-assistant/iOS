@testable import HomeAssistant
@testable import Shared
import Testing
import UIKit
import WebKit

/// A changed web view setting, or a window that changes width class, restyles the themed status-bar strip.
@MainActor
struct WebViewControllerSettingsTests {
    private func makeSUT() -> (WebViewController, WebFrontendOverlayState) {
        // Server.fake() runs a core too old to draw edge to edge, so the strip is always painted.
        let sut = WebViewController(server: .loopback())
        sut.isSceneActive = { _ in true }
        sut.setValue(UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640)), forKey: "view")
        sut.webView = WKWebView()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        return (sut, overlayState)
    }

    private func waitForStrip(_ overlayState: WebFrontendOverlayState) async {
        let deadline = Date().addingTimeInterval(30)
        while overlayState.statusBarColor == nil, Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    @Test func aSettingChangeRepaintsTheStatusBarStripOnAnOlderCore() async {
        let (sut, overlayState) = makeSUT()
        #expect(overlayState.statusBarColor == nil)

        sut.updateWebViewSettingsForNotification()

        await waitForStrip(overlayState)
        #expect(overlayState.statusBarColor == sut.themedStatusBarColor())
    }

    @Test func aChangedWidthClassRepaintsTheStatusBarStrip() async {
        let (sut, overlayState) = makeSUT()

        sut.traitCollectionDidChange(UITraitCollection(horizontalSizeClass: .regular))

        await waitForStrip(overlayState)
        #expect(overlayState.statusBarColor == sut.themedStatusBarColor())
    }
}
