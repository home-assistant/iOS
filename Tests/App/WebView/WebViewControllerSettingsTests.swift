@testable import HomeAssistant
@testable import Shared
import Testing
import UIKit
import WebKit

/// A changed web view setting restyles the themed status-bar strip.
@MainActor
struct WebViewControllerSettingsTests {
    @Test func aSettingChangeRepaintsTheStatusBarStripOnAnOlderCore() async {
        // Server.fake() runs a core too old to draw edge to edge, so the strip is always painted.
        let sut = WebViewController(server: .fake())
        sut.isSceneActive = { _ in true }
        sut.setValue(UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640)), forKey: "view")
        sut.webView = WKWebView()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        #expect(overlayState.statusBarColor == nil)

        sut.updateWebViewSettingsForNotification()

        let deadline = Date().addingTimeInterval(30)
        while overlayState.statusBarColor == nil, Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        #expect(overlayState.statusBarColor == sut.themedStatusBarColor())
    }
}
