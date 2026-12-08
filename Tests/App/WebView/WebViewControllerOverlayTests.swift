@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit
import WebKit

/// What the web view controller puts over the frontend and how its empty state recovers: the error
/// details sheet, alerts stacked over an open overlay, retrying with a cleared cache, and refreshing
/// with and without a server address.
///
/// `.sharedState`: the retry goes through `Current.websiteDataStoreHandler`.
@Suite(.sharedState)
@MainActor
struct WebViewControllerOverlayTests {
    private func makeSUT(reachable: Bool = true) -> (WebViewController, LoadRecordingWebView) {
        // A closed loopback port: nothing the controller loads reaches a real instance.
        let server = Server.fake { info in
            info.connection.set(address: reachable ? URL(string: "http://127.0.0.1:9") : nil, for: .external)
            _ = info.connection.evaluateActiveURL()
        }
        let sut = WebViewController(server: server)
        sut.isSceneActive = { _ in true }
        // KVC-setting the view bypasses loadView/viewDidLoad, so nothing loads on its own.
        sut.setValue(UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640)), forKey: "view")
        let webView = LoadRecordingWebView()
        sut.webView = webView
        sut.isAppInBackground = { false }
        sut.overlayState = WebFrontendOverlayState()
        return (sut, webView)
    }

    /// Hosts the controller in a visible (never key) window for `body`, then takes everything down again.
    private func inWindow(_ sut: WebViewController, _ body: () async throws -> Void) async throws {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: 320, height: 640)
        window.rootViewController = sut
        window.isHidden = false
        defer {
            sut.dismiss(animated: false)
            window.rootViewController = nil
            window.isHidden = true
        }
        try await body()
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    @Test func theLatestLoadErrorCanBeShownInDetail() async throws {
        let (sut, _) = makeSUT()
        try await inWindow(sut) {
            sut.presentLatestLoadErrorDetails()
            #expect(sut.presentedViewController == nil)

            sut.latestLoadError = URLError(.timedOut)
            sut.presentLatestLoadErrorDetails()

            let presented = await waitUntil { sut.presentedViewController != nil }
            #expect(presented)
            #expect(sut.presentedViewController is UIHostingController<ConnectionErrorDetailsView>)
        }
    }

    @Test func anAlertGoesOverWhateverCoversTheFrontend() async throws {
        let (sut, _) = makeSUT()
        try await inWindow(sut) {
            let overlay = UIViewController()
            sut.present(overlay, animated: false)
            let alert = UIAlertController(title: "Alert", message: nil, preferredStyle: .alert)

            sut.presentAlertController(controller: alert, animated: false)

            let presented = await waitUntil { overlay.presentedViewController === alert }
            #expect(presented)
        }
    }

    @Test func retryingClearsTheFrontendCacheThenResetsTheFrontend() {
        let previousHandler = Current.websiteDataStoreHandler
        let handler = MockWebsiteDataStoreHandler()
        Current.websiteDataStoreHandler = handler
        defer { Current.websiteDataStoreHandler = previousHandler }
        let (sut, _) = makeSUT()
        var resets = 0
        sut.resetFrontendAction = { resets += 1 }

        sut.retryClearingFrontendCache()

        #expect(sut.overlayState?.isLoading == true)
        #expect(sut.overlayState?.emptyState == nil)
        #expect(handler.lastDataTypes == WebsiteDataStoreHandlerImpl.frontendAssetDataTypes)
        #expect(resets == 0)
        handler.invokePendingCompletion()
        #expect(resets == 1)
    }

    @Test func withoutAResetActionRecoveringReloadsTheServer() async {
        let (sut, webView) = makeSUT()

        sut.recoverDisconnectedFrontend()

        let loaded = await waitUntil { !webView.loadedRequests.isEmpty }
        #expect(loaded)
        #expect(webView.loadedRequests.first?.url?.host == "127.0.0.1")
    }

    @Test func refreshingAPageAlreadyOnTheServerReloadsIt() async throws {
        let (sut, webView) = makeSUT()
        webView.currentURL = URL(string: "http://127.0.0.1:9/lovelace/0")
        sut.connectionState = .connected

        sut.refresh()

        let markedDisconnected = await waitUntil { sut.connectionState == .disconnected }
        #expect(markedDisconnected)
        #expect(webView.loadedRequests.isEmpty)
    }

    @Test func refreshingWhileDisconnectedWithoutAnAddressAsksForOne() async {
        let (sut, _) = makeSUT(reachable: false)

        sut.connectionState = .connected
        sut.refreshIfDisconnected()
        #expect(sut.overlayState?.showsNoActiveURL == false)

        sut.connectionState = .disconnected
        sut.refreshIfDisconnected()

        let asked = await waitUntil { sut.overlayState?.showsNoActiveURL == true }
        #expect(asked)
    }

    @Test func aDisconnectedFrontendRecoversWhenTheReconnectTimerFires() {
        let (sut, _) = makeSUT()
        var scheduled: [@MainActor () -> Void] = []
        sut.reconnectManager = WebViewReconnectManager(
            configuration: .init(delays: [1]),
            isAppActive: { true },
            scheduleTimer: { _, fire in
                scheduled.append(fire)
                return {}
            }
        )
        var resets = 0
        sut.resetFrontendAction = { resets += 1 }
        sut.connectionState = .disconnected

        sut.showEmptyState()
        #expect(sut.overlayState?.emptyState != nil)
        #expect(scheduled.count == 1)

        scheduled.first?()

        #expect(resets == 1)
        sut.reconnectManager?.stop()
    }

    @Test func pullingToRefreshReloadsTheServer() async {
        let previousServers = Current.servers
        // No servers to update sensors for, so the refresh is all there is to it.
        Current.servers = FakeServerManager(initial: 0)
        defer { Current.servers = previousServers }
        let (sut, webView) = makeSUT()

        sut.pullToRefreshActions()

        let loaded = await waitUntil { !webView.loadedRequests.isEmpty }
        #expect(loaded)
        #expect(webView.loadedRequests.first?.url?.host == "127.0.0.1")
    }

    /// A navigation that starts while the root is being looked up wins over the redirect.
    @Test func aRedirectToTheRootGivesWayToANewerNavigation() async {
        let (sut, webView) = makeSUT()
        webView.currentURL = URL(string: "http://127.0.0.1:9/missing")

        sut.redirectToActiveURLRoot(failedURL: webView.currentURL)
        webView.currentURL = URL(string: "http://127.0.0.1:9/lovelace/1")
        await sut.redirectToRootTask?.value

        #expect(webView.loadedRequests.isEmpty)
    }
}
