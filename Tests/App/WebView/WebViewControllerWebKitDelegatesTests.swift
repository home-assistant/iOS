@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit
import WebKit

/// The WebKit delegate callbacks the load-failure and navigation suites don't reach: new-window
/// requests, response policies for sub-frames, healthy pages and server errors, the restored-page
/// fallback, the JavaScript panels and media capture. Panels present for real, so the controller is
/// put in a window of its own that is hidden again before each test returns.
@Suite(.sharedState)
@MainActor
struct WebViewControllerWebKitDelegatesTests {
    private func makeSUT(reachable: Bool = true) -> WebViewController {
        // A closed loopback port: nothing the controller loads reaches a real instance.
        let server = Server.fake { info in
            info.connection.set(address: reachable ? URL(string: "http://127.0.0.1:9") : nil, for: .external)
        }
        let sut = WebViewController(server: server)
        sut.isSceneActive = { _ in true }
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
        // KVC-setting the view bypasses loadView/viewDidLoad, so nothing loads on its own.
        sut.setValue(containerView, forKey: "view")
        sut.webView = WKWebView(frame: containerView.bounds)
        containerView.addSubview(sut.webView)
        sut.isAppInBackground = { false }
        sut.overlayState = WebFrontendOverlayState()
        return sut
    }

    /// Hosts the controller in a visible (never key) window for `body`, then takes everything down again.
    private func inWindow(_ sut: WebViewController, _ body: (UIWindow) throws -> Void) throws {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: 320, height: 640)
        window.rootViewController = sut
        window.isHidden = false
        defer {
            sut.presentedViewController?.dismiss(animated: false)
            window.rootViewController = nil
            window.isHidden = true
        }
        try body(window)
    }

    private func frameInfo() -> WKFrameInfo {
        let info = WKFrameInfo()
        // WebKit objects made outside WebKit must never be released (see `StubNavigationResponse`).
        _ = Unmanaged.passRetained(info)
        return info
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    // MARK: - New windows

    @Test func aLinkForANewWindowOpensInTheBrowserInstead() async throws {
        try await RecordingURLOpener.with { opener in
            let sut = makeSUT()
            let url = try #require(URL(string: "https://www.home-assistant.io/integrations"))
            let features = WKWindowFeatures()
            _ = Unmanaged.passRetained(features)

            let created = sut.webView(
                sut.webView,
                createWebViewWith: WKWebViewConfiguration(),
                for: StubNewWindowNavigationAction(request: URLRequest(url: url)),
                windowFeatures: features
            )

            #expect(created == nil)
            #expect(opener.openedURLs.map(\.url) == [url])
        }
    }

    @Test func aNewWindowWithoutAURLOpensNothing() async throws {
        try await RecordingURLOpener.with { opener in
            let sut = makeSUT()
            var request = try URLRequest(url: #require(URL(string: "https://example.com")))
            request.url = nil
            let features = WKWindowFeatures()
            _ = Unmanaged.passRetained(features)

            let created = sut.webView(
                sut.webView,
                createWebViewWith: WKWebViewConfiguration(),
                for: StubNewWindowNavigationAction(request: request),
                windowFeatures: features
            )

            #expect(created == nil)
            #expect(opener.openedURLs.isEmpty)
        }
    }

    // MARK: - Downloads

    @Test func aDownloadIsHandedToTheDownloadManager() async throws {
        let coordinator = MockAppCoordinator()
        let previousCoordinator = Current.sceneManager.appCoordinator.value
        Current.sceneManager.registerAppCoordinator(coordinator)
        defer {
            if let previousCoordinator {
                Current.sceneManager.registerAppCoordinator(previousCoordinator)
            }
        }
        let sut = makeSUT()
        // A closed loopback port: the download fails without reaching anything.
        let url = try #require(URL(string: "http://127.0.0.1:9/backup.tar"))
        let download = await sut.webView.startDownload(using: URLRequest(url: url))

        sut.webView(
            sut.webView,
            navigationAction: StubNewWindowNavigationAction(request: URLRequest(url: url)),
            didBecome: download
        )

        let shown = await waitUntil { !coordinator.shownDownloadManagers.isEmpty }
        #expect(shown)
        #expect(download.delegate === coordinator.shownDownloadManagers.first)
        download.cancel { _ in }
    }

    // MARK: - Response policy

    @Test func aSubFrameResponseIsAllowedEvenWhenItFailed() throws {
        let sut = makeSUT()
        var decision: WKNavigationResponsePolicy?

        try sut.webView(
            sut.webView,
            decidePolicyFor: StubNavigationResponse(
                url: #require(URL(string: "http://127.0.0.1:9/frame")),
                statusCode: 500,
                isForMainFrame: false
            )
        ) { decision = $0 }

        #expect(decision == .allow)
        #expect(!sut.lastNavigationWasServerError)
    }

    @Test func aHealthyMainFrameResponseIsAllowed() throws {
        let sut = makeSUT()
        sut.lastNavigationWasServerError = true
        var decision: WKNavigationResponsePolicy?

        try sut.webView(
            sut.webView,
            decidePolicyFor: StubNavigationResponse(
                url: #require(URL(string: "http://127.0.0.1:9/lovelace")),
                statusCode: 200
            )
        ) { decision = $0 }

        #expect(decision == .allow)
        #expect(!sut.lastNavigationWasServerError)
    }

    @Test func aServerErrorIsReplacedByTheEmptyState() throws {
        let sut = makeSUT()
        let url = try #require(URL(string: "http://127.0.0.1:9/lovelace"))
        var decision: WKNavigationResponsePolicy?

        sut.webView(
            sut.webView,
            decidePolicyFor: StubNavigationResponse(url: url, statusCode: 502, headerFields: ["cf-ray": "abc"])
        ) { decision = $0 }

        #expect(decision == .cancel)
        #expect(sut.lastNavigationWasServerError)
        #expect(sut.didHandleServerErrorResponse)
        #expect((sut.latestLoadError as? URLError)?.code == .badServerResponse)
        #expect((sut.latestLoadError as? URLError)?.failingURL == url)
        #expect(sut.connectionState == .disconnected)
        #expect(sut.overlayState?.emptyState != nil)
    }

    @Test func aFailedRestoredPageFallsBackToTheServersOwnPage() async throws {
        let sut = makeSUT()
        let webView = LoadRecordingWebView()
        sut.webView = webView
        let restored = try #require(URL(string: "http://127.0.0.1:9/lovelace/gone"))
        sut.initialURL = restored
        var decision: WKNavigationResponsePolicy?

        sut.webView(sut.webView, decidePolicyFor: StubNavigationResponse(url: restored, statusCode: 404)) {
            decision = $0
        }

        #expect(sut.initialURL == nil)
        let decided = await waitUntil { decision != nil }
        #expect(decided)
        #expect(decision == .cancel)
        let loaded = await waitUntil { !webView.loadedRequests.isEmpty }
        #expect(loaded)
        #expect(webView.loadedRequests.first?.url?.host == "127.0.0.1")
        #expect(webView.loadedRequests.first?.url?.query == "external_auth=1")
    }

    @Test func aFailedRestoredPageIsShownWhenTheServerHasNoURL() async throws {
        let sut = makeSUT(reachable: false)
        let restored = try #require(URL(string: "http://127.0.0.1:9/lovelace/gone"))
        sut.initialURL = restored
        var decision: WKNavigationResponsePolicy?

        sut.webView(sut.webView, decidePolicyFor: StubNavigationResponse(url: restored, statusCode: 404)) {
            decision = $0
        }

        let decided = await waitUntil { decision != nil }
        #expect(decided)
        #expect(decision == .allow)
        #expect(sut.initialURL == nil)
    }

    // MARK: - JavaScript panels

    @Test func aConfirmPanelAnswersWithTheButtonTapped() throws {
        let sut = makeSUT()
        try inWindow(sut) { _ in
            var answers = [Bool]()

            sut.webView(sut.webView, runJavaScriptConfirmPanelWithMessage: "Delete?", initiatedByFrame: frameInfo()) {
                answers.append($0)
            }
            let alert = try #require(sut.presentedViewController as? UIAlertController)
            #expect(alert.message == "Delete?")
            #expect(alert.preferredStyle == .actionSheet)
            #expect(alert.actions.map(\.title) == [L10n.Alerts.Confirm.ok, L10n.Alerts.Confirm.cancel])

            alert.actions[0].ha_handler(alert.actions[0])
            alert.actions[1].ha_handler(alert.actions[1])
            #expect(answers == [true])

            // A second panel while the first is still up is declined straight away.
            sut.webView(sut.webView, runJavaScriptConfirmPanelWithMessage: "Again?", initiatedByFrame: frameInfo()) {
                answers.append($0)
            }
            #expect(answers == [true, false])
            #expect(sut.presentedViewController === alert)
        }

        let cancelSUT = makeSUT()
        try inWindow(cancelSUT) { _ in
            var answers = [Bool]()
            cancelSUT.webView(
                cancelSUT.webView,
                runJavaScriptConfirmPanelWithMessage: "Delete?",
                initiatedByFrame: frameInfo()
            ) { answers.append($0) }
            let alert = try #require(cancelSUT.presentedViewController as? UIAlertController)
            alert.actions[1].ha_handler(alert.actions[1])
            #expect(answers == [false])
        }
    }

    @Test func aConfirmPanelIsACenteredAlertInARegularWidthWindow() throws {
        let sut = makeSUT()
        try inWindow(sut) { _ in
            guard #available(iOS 17.0, *) else { return }
            sut.webView.traitOverrides.horizontalSizeClass = .regular
            sut.webView.updateTraitsIfNeeded()

            sut
                .webView(
                    sut.webView,
                    runJavaScriptConfirmPanelWithMessage: "Sure?",
                    initiatedByFrame: frameInfo()
                ) { _ in
                }

            let alert = try #require(sut.presentedViewController as? UIAlertController)
            #expect(alert.preferredStyle == .alert)
        }
    }

    @Test func aTextInputPanelAnswersWithTheTextTyped() throws {
        let sut = makeSUT()
        try inWindow(sut) { _ in
            var answers = [String?]()

            sut.webView(
                sut.webView,
                runJavaScriptTextInputPanelWithPrompt: "Name?",
                defaultText: "Kitchen",
                initiatedByFrame: frameInfo()
            ) { answers.append($0) }
            let alert = try #require(sut.presentedViewController as? UIAlertController)
            let field = try #require(alert.textFields?.first)
            #expect(alert.message == "Name?")
            #expect(field.text == "Kitchen")

            field.text = "Living room"
            alert.actions[0].ha_handler(alert.actions[0])
            alert.actions[1].ha_handler(alert.actions[1])
            #expect(answers == ["Living room"])

            sut.webView(
                sut.webView,
                runJavaScriptTextInputPanelWithPrompt: "Again?",
                defaultText: nil,
                initiatedByFrame: frameInfo()
            ) { answers.append($0) }
            #expect(answers == ["Living room", nil])
        }

        let cancelSUT = makeSUT()
        try inWindow(cancelSUT) { _ in
            var answers = [String?]()
            cancelSUT.webView(
                cancelSUT.webView,
                runJavaScriptTextInputPanelWithPrompt: "Name?",
                defaultText: "Kitchen",
                initiatedByFrame: frameInfo()
            ) { answers.append($0) }
            let alert = try #require(cancelSUT.presentedViewController as? UIAlertController)
            alert.actions[1].ha_handler(alert.actions[1])
            #expect(answers == [nil])
        }
    }

    @Test func anAlertPanelCompletesOnceDismissed() throws {
        let sut = makeSUT()
        try inWindow(sut) { _ in
            var completions = 0

            sut.webView(sut.webView, runJavaScriptAlertPanelWithMessage: "Saved", initiatedByFrame: frameInfo()) {
                completions += 1
            }
            let alert = try #require(sut.presentedViewController as? UIAlertController)
            #expect(alert.message == "Saved")
            #expect(completions == 0)

            alert.actions[0].ha_handler(alert.actions[0])
            #expect(completions == 1)

            sut.webView(sut.webView, runJavaScriptAlertPanelWithMessage: "Again", initiatedByFrame: frameInfo()) {
                completions += 1
            }
            #expect(completions == 2)
        }
    }

    @Test func mediaCaptureIsGranted() throws {
        let sut = makeSUT()
        var decision: WKPermissionDecision?
        // WebKit only hands out origins itself; the delegate never reads it, so a bare instance will do.
        let origin = try #require(
            (WKSecurityOrigin.self as AnyObject).perform(NSSelectorFromString("new"))?
                .takeRetainedValue() as? WKSecurityOrigin
        )
        _ = Unmanaged.passRetained(origin)

        sut.webView(
            sut.webView,
            requestMediaCapturePermissionFor: origin,
            initiatedByFrame: frameInfo(),
            type: .camera
        ) { decision = $0 }

        #expect(decision == .grant)
    }
}
