@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit
import WebKit

/// What the frontend screen's view model does with the web view it hosts: the sidebar navigating it and
/// reading its local storage, an empty state arriving while the loader is up, and the pull-to-refresh fade.
@Suite(.sharedState)
@MainActor
struct HomeAssistantViewModelWiringTests {
    /// A server on a closed loopback port, so nothing the controller loads reaches a real instance.
    private var server: Server {
        .fake { info in
            info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        }
    }

    private func makeController(server: Server) -> (WebViewController, LoadRecordingWebView) {
        let controller = WebViewController(server: server)
        controller.isSceneActive = { _ in true }
        // KVC-setting the view bypasses loadView/viewDidLoad, so nothing loads on its own.
        controller.setValue(UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640)), forKey: "view")
        let webView = LoadRecordingWebView()
        controller.webView = webView
        controller.isAppInBackground = { false }
        return (controller, webView)
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    @Test func aSidebarPageOpensInTheHostedWebView() async {
        let server = server
        let sut = HomeAssistantViewModel(server: server)
        let (controller, webView) = makeController(server: server)
        sut.webViewController = controller

        // This core is too old to navigate through the frontend, so the page is loaded directly.
        sut.sidebar.onNavigate?("/energy")

        let loaded = await waitUntil { !webView.loadedRequests.isEmpty }
        #expect(loaded)
        #expect(webView.loadedRequests.first?.url?.path == "/energy")
    }

    @Test func theSidebarReadsLocalStorageThroughTheHostedWebView() async throws {
        let sut = HomeAssistantViewModel(server: server)
        let readStorage = try #require(sut.sidebar.readLocalStorage)

        var withoutWebView: String?? = .none
        readStorage("sidebarPanelOrder") { withoutWebView = .some($0) }
        #expect(withoutWebView == .some(nil))

        let controller = WebViewController(server: server)
        // Its own non-persistent store, so the stored value does not outlive the test.
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        let webView = WKWebView(frame: .zero, configuration: configuration)
        controller.webView = webView
        sut.webViewController = controller
        try webView.loadHTMLString(
            "<script>localStorage.setItem('sidebarPanelOrder', '[\"energy\"]')</script>",
            baseURL: #require(URL(string: "http://127.0.0.1:9/"))
        )
        let ready = await waitUntil { !webView.isLoading && webView.url != nil }
        #expect(ready)
        var stored: String?? = .none
        readStorage("sidebarPanelOrder") { stored = .some($0) }

        let answered = await waitUntil { stored != nil }
        #expect(answered)
        #expect(stored == .some("[\"energy\"]"))
    }

    @Test func anEmptyStateWaitsForTheLoaderAndThenCoversTheFrontend() {
        let server = server
        let sut = HomeAssistantViewModel(server: server)
        let emptyState = HomeAssistantStandByView.previewEmptyState(style: .disconnected, server: server)
        #expect(sut.isFullScreenLoaderMounted)

        sut.overlayState.emptyState = emptyState
        // Shown only once the loader has been up for its minimum duration.
        #expect(sut.displayedEmptyState == nil)

        sut.overlayState.emptyState = nil
        sut.loaderMinimumDurationElapsed = true
        sut.isFullScreenLoaderVisible = false
        sut.isWebViewCoveredByStandBy = false
        sut.overlayState.emptyState = emptyState

        #expect(sut.displayedEmptyState != nil)
        #expect(sut.isFullScreenLoaderVisible)
        #expect(sut.isWebViewCoveredByStandBy)
    }

    @Test func pullingDownFadesTheFrontendInProportion() {
        let sut = HomeAssistantViewModel(server: server)
        sut.isWebViewCoveredByStandBy = false
        sut.contentOpacity = 1

        sut.pullToRefreshProgress = 0.25

        #expect(sut.showsPullToRefresh)
        #expect(sut.webViewContentOpacity == 0.75)
    }
}
