@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit
import WebKit

/// How the web view is set up: which media needs a tap before it plays, and a controller asked to load
/// straight away building its web view and starting on the server's page.
///
/// `.sharedState`: the media setting lives in the app's preferences.
@Suite(.sharedState)
@MainActor
struct WebViewControllerConfigurationTests {
    @Test func videoCanBeMadeToWaitForATap() {
        let previous = Current.settingsStore.mediaTypesRequiringUserActionForPlayback
        defer { Current.settingsStore.mediaTypesRequiringUserActionForPlayback = previous }

        Current.settingsStore.mediaTypesRequiringUserActionForPlayback = [.video]
        #expect(WebViewController.makeWebViewConfiguration().mediaTypesRequiringUserActionForPlayback == .video)

        Current.settingsStore.mediaTypesRequiringUserActionForPlayback = [.audio, .video]
        #expect(WebViewController.makeWebViewConfiguration().mediaTypesRequiringUserActionForPlayback == [
            .audio,
            .video,
        ])
    }

    @Test func aControllerAskedToLoadStraightAwayBuildsItsWebView() {
        let sut = WebViewController(server: .loopback(), shouldLoadImmediately: true)

        #expect(sut.isViewLoaded)
        #expect(sut.webView != nil)
        sut.retireFrontend()
    }
}
