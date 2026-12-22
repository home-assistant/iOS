import Alamofire
import Combine
import GRDB
@testable import HomeAssistant
@testable import Shared
import UIKit
import WebKit
import XCTest

@MainActor
final class WebViewControllerTests: XCTestCase {
    private var previousCachedApis: [Identifier<Server>: HomeAssistantAPI]!

    override func setUp() {
        super.setUp()
        previousCachedApis = Current.cachedApis
    }

    override func tearDown() {
        // The code under test caches an API for its server. XCTest keeps this test case alive for the
        // whole run, and an API left in the cache stays registered with the app's sensor container,
        // which every later sensor signal fans out to.
        Current.cachedApis = previousCachedApis
        previousCachedApis = nil
        super.tearDown()
    }

    func testStoredDashboardLoadsInWebKitAndPreviewTracksWebViewBounds() async throws {
        let sut = makeSUT()
        let overlay = WebFrontendOverlayState()
        sut.overlayState = overlay
        sut.isAppInBackground = { false }
        let web = WKWebView(frame: CGRect(x: 12, y: 30, width: 290, height: 550))
        sut.webView = web
        sut.view.addSubview(web)
        let url = try XCTUnwrap(URL(string: "https://dashboard.invalid/?external_auth=1"))
        let cache = try XCTUnwrap(sut.dashboardStore(for: url))
        let previous = Current.settingsStore.prefs.object(forKey: "localDashboardEnabled")
        Current.settingsStore.localDashboardEnabled = true
        defer {
            sut.discardLocalDashboard()
            cache.remove()
            Current.settingsStore.prefs.set(previous, forKey: "localDashboardEnabled")
        }
        let response = try XCTUnwrap(HTTPURLResponse(
            url: url, statusCode: 200, httpVersion: nil, headerFields: ["Content-Type": "text/html"]
        ))
        let html = "<head><title>Stored</title></head><home-assistant></home-assistant><!-- /frontend_latest/ -->"
        try cache.savePage(Data(html.utf8), response: response)
        let image = UIGraphicsImageRenderer(size: web.bounds.size).image { context in
            UIColor.blue.setFill()
            context.fill(web.bounds)
        }
        try cache.savePreview(XCTUnwrap(image.jpegData(compressionQuality: 0.8)))
        await sut.startDashboard(URLRequest(url: url))
        await waitUntil({ web.title == "Stored" && overlay.dashboardPreview != nil }, timeout: 10)
        XCTAssertEqual(web.url, url)
        sut.view.layoutIfNeeded()
        XCTAssertEqual(sut.dashboardImageView?.frame, web.frame)
        web.frame = CGRect(x: 0, y: 18, width: 320, height: 400)
        sut.view.setNeedsLayout()
        sut.view.layoutIfNeeded()
        XCTAssertEqual(sut.dashboardImageView?.frame, web.frame)
        XCTAssertTrue(web.accessibilityElementsHidden)
        overlay.dashboardPreview = nil
        XCTAssertFalse(web.accessibilityElementsHidden)
        XCTAssertNil(sut.dashboardImageView?.superview)
        sut.connectionState = .authInvalid
        XCTAssertNil(sut.dashboardCache)
        XCTAssertNil(cache.page())
        XCTAssertNil(cache.preview())
    }

    func testDashboardFetchDeclinesRedirects() throws {
        let original = try XCTUnwrap(URL(string: "https://example.invalid"))
        let other = try XCTUnwrap(URL(string: "https://other.invalid"))
        let response = try XCTUnwrap(HTTPURLResponse(
            url: original, statusCode: 302, httpVersion: nil, headerFields: ["Location": other.absoluteString]
        ))
        let session = URLSession(configuration: .ephemeral)
        defer { session.invalidateAndCancel() }
        var called = false
        DashboardPageDelegate().urlSession(
            session, task: session.dataTask(with: original),
            willPerformHTTPRedirection: response, newRequest: URLRequest(url: other)
        ) { request in
            called = true
            XCTAssertNil(request)
        }
        XCTAssertTrue(called)
    }

    func testLogoutRemovesStoredDashboardEvenWithoutAnActiveCache() throws {
        let sut = makeSUT()
        let url = try XCTUnwrap(URL(string: "https://dashboard.invalid/?external_auth=1"))
        let old = try XCTUnwrap(sut.dashboardStore(for: url))
        defer { old.remove() }
        try old.savePreview(Data([1]))
        XCTAssertNotNil(old.preview())
        XCTAssertNil(sut.dashboardCache)
        sut.connectionState = .authInvalid
        XCTAssertNil(try XCTUnwrap(sut.dashboardStore(for: url)).preview())
    }

    func testInvalidLoginRemovesStoredAndVisibleDashboard() throws {
        let sut = makeSUT()
        let overlay = WebFrontendOverlayState()
        sut.overlayState = overlay
        let cache = try XCTUnwrap(LocalDashboardCache(
            serverID: sut.server.identifier.rawValue, login: "test", version: "1",
            url: XCTUnwrap(URL(string: "https://example.invalid/?external_auth=1"))
        ))
        defer { cache.remove() }
        sut.dashboardCache = cache
        try cache.savePreview(Data([1]))
        overlay.dashboardPreview = (UIImage(), Date())
        sut.connectionState = .authInvalid
        XCTAssertNil(sut.dashboardCache)
        XCTAssertNil(overlay.dashboardPreview)
        XCTAssertNil(cache.preview())
    }

    func testBackgroundDismissesDashboardPreview() {
        let sut = makeSUT()
        let overlay = WebFrontendOverlayState()
        sut.overlayState = overlay
        overlay.dashboardPreview = (UIImage(), Date())
        sut.handleSceneDidEnterBackground()
        XCTAssertNil(overlay.dashboardPreview)
    }

    func testRetirementDismissesDashboardPreview() {
        let sut = makeSUT()
        let overlay = WebFrontendOverlayState()
        sut.overlayState = overlay
        overlay.dashboardPreview = (UIImage(), Date())
        sut.retireFrontend()
        XCTAssertNil(overlay.dashboardPreview)
    }

    func testMakeWebViewConfigurationRequiresUserActionForAudioPlayback() {
        let config = WebViewController.makeWebViewConfiguration()

        XCTAssertTrue(config.allowsInlineMediaPlayback)
        XCTAssertEqual(config.mediaTypesRequiringUserActionForPlayback, .audio)
    }

    func testEmptyStateStyleUsesUnauthenticatedVariantForAuthInvalidConnectionState() {
        let sut = makeSUT()

        let style = sut.emptyStateStyle(for: .authInvalid)

        XCTAssertEqual(style, .unauthenticated)
    }

    func testEmptyStateStyleExplainsATokenAcceptedAgainAfterARefusal() throws {
        let server = Server.fake()
        let serverID = server.identifier.rawValue
        let refreshToken = server.info.token.refreshToken
        let previousPrefs = HANetworkingEnvironment.current.prefs
        let suiteName = "WebViewControllerTests-\(UUID().uuidString)"
        HANetworkingEnvironment.current.prefs = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer {
            HANetworkingEnvironment.current.prefs.removePersistentDomain(forName: suiteName)
            HANetworkingEnvironment.current.prefs = previousPrefs
        }
        let history = RefreshTokenHistory()
        history.recordRefusal(of: refreshToken, for: serverID)
        history.recordAcceptance(of: refreshToken, storing: refreshToken, for: serverID)
        let sut = makeSUT(server: server)

        let style = sut.emptyStateStyle(for: .authInvalid)

        XCTAssertEqual(style, .answeredByAnotherServer)
    }

    func testEmptyStateStyleUsesDisconnectedVariantForDisconnectedConnectionState() {
        let sut = makeSUT()

        let style = sut.emptyStateStyle(for: .disconnected)

        XCTAssertEqual(style, .disconnected)
    }

    /// A deliberate log out has to read as "log back in", not as the expired session the same
    /// authentication-less connection state means everywhere else.
    func testEmptyStateStyleUsesLoggedOutVariantAfterLogOut() {
        let sut = makeSUT()
        sut.didLogOut = true

        XCTAssertEqual(sut.emptyStateStyle(for: .authInvalid), .loggedOut)
        XCTAssertEqual(sut.emptyStateStyle(for: .disconnected), .loggedOut)
    }

    /// Logging out keeps the server registered, so the way back in is the empty state asking for a
    /// log in rather than the app switching to another server or dropping this one.
    func testShowLoggedOutStateKeepsServerAndPublishesLoggedOutEmptyState() {
        let server = Server.fake()
        let sut = makeSUT(server: server)
        // Entering the logged-out state parks the web view on a blank page, so it needs a real one.
        sut.webView = WKWebView(frame: .zero)
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.showLoggedOutState()

        XCTAssertTrue(sut.didLogOut)
        XCTAssertEqual(sut.connectionState, .authInvalid)
        XCTAssertEqual(overlayState.connectionState, .authInvalid)
        XCTAssertEqual(overlayState.emptyState?.style, .loggedOut)
        XCTAssertEqual(overlayState.emptyState?.server.identifier, server.identifier)
    }

    /// Re-authenticating from the server's settings has to bring a logged-out web view back, while a
    /// re-authentication of some other server leaves it alone.
    func testReauthenticationFromSettingsLeavesTheLoggedOutState() async {
        let server = Server.fake()
        let sut = makeSUT(server: server)
        sut.webView = WKWebView(frame: .zero)
        sut.overlayState = WebFrontendOverlayState()
        sut.observeConnectionNotifications()
        sut.showLoggedOutState()

        NotificationCenter.default.post(
            name: ServerReauthenticator.didReauthenticateNotification,
            object: Server.fake(identifier: .init(rawValue: "other-server"))
        )
        await Task.yield()
        XCTAssertTrue(sut.didLogOut)

        // A successful reauthentication resets the state to unknown, then refresh()
        // asynchronously marks it disconnected for the hard reload. Hold that lookup
        // until we have observed the reset, even on a fast network.
        let previous = Current.connectivity.refreshNetworkInformation
        let (lookup, release) = AsyncStream<Void>.makeStream()
        Current.connectivity.refreshNetworkInformation = {
            for await _ in lookup {}
        }
        defer {
            Current.connectivity.refreshNetworkInformation = previous
            release.finish()
        }

        NotificationCenter.default.post(name: ServerReauthenticator.didReauthenticateNotification, object: server)
        await waitUntil({ !sut.didLogOut })

        XCTAssertFalse(sut.didLogOut)
        XCTAssertEqual(sut.connectionState, .unknown)
    }

    func testUpdateFrontendConnectionStateDoesNotDowngradeAuthInvalidToDisconnected() {
        let sut = makeSUT()
        sut.connectionState = .authInvalid

        sut.updateFrontendConnectionState(state: FrontEndConnectionState.disconnected.rawValue)

        XCTAssertEqual(sut.connectionState, .authInvalid)
        XCTAssertNil(sut.emptyStateTimer)
    }

    func testUpdateFrontendConnectionStateSchedulesTimerForDisconnectedState() {
        let sut = makeSUT()

        sut.updateFrontendConnectionState(state: FrontEndConnectionState.disconnected.rawValue)

        XCTAssertEqual(sut.connectionState, .disconnected)
        XCTAssertNotNil(sut.emptyStateTimer)
    }

    /// Going back to a page WebKit kept in its page cache restarts the stand-by loader, but the restored
    /// frontend already fired its one and only `frontend/loaded` and never fires it again, so the restore
    /// itself has to report the frontend as loaded or the loader covers a working page forever.
    func testFrontendRestoredFromPageCacheReportsLoaded() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.connectionState = .connected
        overlayState.connectionState = .unknown

        sut.handleFrontendRestoredFromPageCache()

        XCTAssertEqual(sut.connectionState, .loaded)
        XCTAssertEqual(overlayState.connectionState, .loaded)
    }

    /// `connectionState` belongs to the page the user navigated away to, not to the restored one, so a
    /// connection lost while they were elsewhere must not suppress the restore.
    func testFrontendRestoredFromPageCacheReportsLoadedEvenAfterTheInterimPageDisconnected() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.connectionState = .disconnected
        overlayState.connectionState = .unknown

        sut.handleFrontendRestoredFromPageCache()

        XCTAssertEqual(sut.connectionState, .loaded)
        XCTAssertEqual(overlayState.connectionState, .loaded)
    }

    /// Credentials the server rejected stay rejected across a restore, so the re-authentication empty
    /// state has to survive it.
    func testFrontendRestoredFromPageCacheIsIgnoredWhileAuthenticationIsInvalid() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.connectionState = .authInvalid
        overlayState.connectionState = .unknown

        sut.handleFrontendRestoredFromPageCache()

        XCTAssertEqual(sut.connectionState, .authInvalid)
        XCTAssertEqual(overlayState.connectionState, .unknown)
    }

    func testShowEmptyStatePublishesContentWithErrorDetailsButtonWhenLatestLoadErrorExists() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.connectionState = .disconnected
        sut.latestLoadError = URLError(.notConnectedToInternet)

        sut.showEmptyState()

        XCTAssertEqual(overlayState.emptyState?.style, .disconnected)
        XCTAssertEqual(overlayState.emptyState?.showsErrorDetailsButton, true)
    }

    func testHideEmptyStateClearsPublishedContent() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.showEmptyState()
        XCTAssertNotNil(overlayState.emptyState)

        sut.hideEmptyState()

        XCTAssertNil(overlayState.emptyState)
    }

    /// The frontend usually loses its connection *because* the scene went to the background, and gets it back
    /// as soon as it is on screen again. Showing the empty state in the meantime would greet the returning
    /// user with an error that is already out of date.
    func testShowEmptyStateIsDeferredWhileTheSceneIsNotActive() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.isSceneActive = { _ in false }
        sut.connectionState = .disconnected

        sut.showEmptyState()

        XCTAssertNil(overlayState.emptyState)
        XCTAssertTrue(sut.isEmptyStateDeferredUntilActive)
    }

    func testShowEmptyStateIsNotDeferredForAuthenticationProblemsWhileTheSceneIsNotActive() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.isSceneActive = { _ in false }
        sut.connectionState = .authInvalid

        sut.showEmptyState()

        XCTAssertEqual(overlayState.emptyState?.style, .unauthenticated)
        XCTAssertFalse(sut.isEmptyStateDeferredUntilActive)
    }

    func testBecomingActiveGivesADeferredEmptyStateTheGracePeriodInsteadOfShowingIt() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.isSceneActive = { _ in false }
        sut.connectionState = .disconnected
        sut.showEmptyState()

        sut.isSceneActive = { _ in true }
        sut.handleSceneDidActivate()

        XCTAssertFalse(sut.isEmptyStateDeferredUntilActive)
        XCTAssertNil(overlayState.emptyState)
        XCTAssertNotNil(sut.emptyStateTimer)
    }

    func testBecomingActiveDropsADeferredEmptyStateOnceTheFrontendIsReady() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.isEmptyStateDeferredUntilActive = true
        sut.connectionState = .loaded

        sut.handleSceneDidActivate()

        XCTAssertFalse(sut.isEmptyStateDeferredUntilActive)
        XCTAssertNil(overlayState.emptyState)
        XCTAssertNil(sut.emptyStateTimer)
    }

    func testHideEmptyStateForgetsADeferredEmptyState() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.isSceneActive = { _ in false }
        sut.connectionState = .disconnected
        sut.showEmptyState()

        sut.hideEmptyState()
        sut.isSceneActive = { _ in true }
        sut.handleSceneDidActivate()

        XCTAssertFalse(sut.isEmptyStateDeferredUntilActive)
        XCTAssertNil(sut.emptyStateTimer)
    }

    /// A grace period the scene slept through gave the frontend no time to reconnect, so it starts over.
    func testBecomingActiveAfterTheBackgroundRestartsAPendingGracePeriod() throws {
        let sut = makeSUT()
        sut.updateFrontendConnectionState(state: FrontEndConnectionState.disconnected.rawValue)
        let pendingTimer = try XCTUnwrap(sut.emptyStateTimer)

        sut.handleSceneDidEnterBackground()
        sut.handleSceneDidActivate()

        XCTAssertFalse(pendingTimer.isValid)
        XCTAssertNotNil(sut.emptyStateTimer)
        XCTAssertFalse(pendingTimer === sut.emptyStateTimer)
    }

    /// Dismissing a system alert activates the scene again without it having been away.
    func testBecomingActiveWithoutBackgroundingKeepsAPendingGracePeriod() throws {
        let sut = makeSUT()
        sut.updateFrontendConnectionState(state: FrontEndConnectionState.disconnected.rawValue)
        let pendingTimer = try XCTUnwrap(sut.emptyStateTimer)

        sut.handleSceneDidActivate()

        XCTAssertTrue(pendingTimer === sut.emptyStateTimer)
        XCTAssertTrue(pendingTimer.isValid)
    }

    /// A page that loaded while the scene was away is still waiting for its `config/get` reply, and nothing
    /// else would make the frontend ask again.
    func testBecomingActiveDeliversFrontendMessagesHeldInTheBackground() {
        let sut = makeSUT()
        let externalMessageHandler = MockWebViewExternalMessageHandler()
        sut.webViewExternalMessageHandler = externalMessageHandler
        let scriptMessageHandler = sut.webViewScriptMessageHandler
        scriptMessageHandler.isAppInBackground = { true }
        scriptMessageHandler.handle(messageName: "externalBus", messageBody: ["id": 1, "type": "config/get"])

        scriptMessageHandler.isAppInBackground = { false }
        sut.handleSceneDidActivate()

        XCTAssertEqual(externalMessageHandler.handledExternalMessages.map { $0["type"] as? String }, ["config/get"])
    }

    /// A cold launch into Assist can load the page while the app is still in the background, and the scene may
    /// already be active by the time Assist closes, so closing it has to hand those reports over too.
    func testOverlayDismissalDeliversFrontendMessagesHeldInTheBackground() {
        let sut = makeSUT()
        let externalMessageHandler = MockWebViewExternalMessageHandler()
        sut.webViewExternalMessageHandler = externalMessageHandler
        let scriptMessageHandler = sut.webViewScriptMessageHandler
        scriptMessageHandler.isAppInBackground = { true }
        scriptMessageHandler.handle(messageName: "externalBus", messageBody: ["id": 1, "type": "config/get"])

        scriptMessageHandler.isAppInBackground = { false }
        sut.handleOverlayDismissed()

        XCTAssertEqual(externalMessageHandler.handledExternalMessages.map { $0["type"] as? String }, ["config/get"])
    }

    /// Only a return from the background tells the host: dismissing a system alert activates the scene without
    /// it having been away.
    func testBecomingActiveTellsTheHostOnlyWhenTheSceneReturnsFromTheBackground() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        var returns = 0
        let subscription = overlayState.sceneReturnedFromBackground.sink { returns += 1 }
        defer { subscription.cancel() }

        sut.handleSceneDidActivate()
        XCTAssertEqual(returns, 0)

        sut.handleSceneDidEnterBackground()
        sut.handleSceneDidActivate()
        XCTAssertEqual(returns, 1)
    }

    /// Multi-window: another window going to the background says nothing about this frontend.
    func testSceneNotificationsFromAnotherSceneAreIgnored() throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let sut = makeSUT()
        window.addSubview(sut.view)
        sut.updateFrontendConnectionState(state: FrontEndConnectionState.disconnected.rawValue)
        let pendingTimer = try XCTUnwrap(sut.emptyStateTimer)

        sut.sceneDidEnterBackground(Notification(name: UIScene.didEnterBackgroundNotification, object: nil))
        sut.sceneDidActivate(Notification(name: UIScene.didActivateNotification, object: nil))

        XCTAssertFalse(sut.didEnterBackgroundSinceLastActivation)
        XCTAssertTrue(pendingTimer === sut.emptyStateTimer)
    }

    func testSceneNotificationsFromTheFrontendsOwnSceneAreHandled() throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let sut = makeSUT()
        window.addSubview(sut.view)
        sut.updateFrontendConnectionState(state: FrontEndConnectionState.disconnected.rawValue)
        let pendingTimer = try XCTUnwrap(sut.emptyStateTimer)

        sut.sceneDidEnterBackground(Notification(name: UIScene.didEnterBackgroundNotification, object: scene))
        XCTAssertTrue(sut.didEnterBackgroundSinceLastActivation)
        sut.sceneDidActivate(Notification(name: UIScene.didActivateNotification, object: scene))

        XCTAssertFalse(sut.didEnterBackgroundSinceLastActivation)
        XCTAssertFalse(pendingTimer === sut.emptyStateTimer)
    }

    func testSceneActivityFollowsTheSceneWhenThereIsOneAndTheApplicationOtherwise() throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let sut = WebViewController(server: .fake())

        XCTAssertEqual(sut.isSceneActive(scene), scene.activationState == .foregroundActive)
        XCTAssertEqual(sut.isSceneActive(nil), UIApplication.shared.applicationState == .active)
    }

    /// A frontend that is not in a window (off screen behind another tab) cannot tell the scenes apart, so
    /// it follows every scene the way it would follow the application's state.
    func testSceneNotificationsReachAFrontendWithoutAWindow() throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let sut = makeSUT()

        sut.sceneDidEnterBackground(Notification(name: UIScene.didEnterBackgroundNotification, object: scene))

        XCTAssertTrue(sut.didEnterBackgroundSinceLastActivation)
    }

    func testExternalAuthFailureMarksDisconnectedAndArmsEmptyStateTimer() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.handleExternalAuthFailure(error: URLError(.notConnectedToInternet))

        XCTAssertEqual(sut.connectionState, .disconnected)
        XCTAssertEqual(overlayState.connectionState, .disconnected)
        XCTAssertEqual((sut.latestLoadError as? URLError)?.code, .notConnectedToInternet)
        XCTAssertNotNil(sut.emptyStateTimer)
    }

    func testExternalAuthFailureUnwrapsSessionTaskErrorForTheDetailsScreen() {
        let sut = makeSUT()
        sut.overlayState = WebFrontendOverlayState()

        sut.handleExternalAuthFailure(
            error: AFError.sessionTaskFailed(error: URLError(.notConnectedToInternet))
        )

        XCTAssertEqual((sut.latestLoadError as? URLError)?.code, .notConnectedToInternet)
    }

    func testExternalAuthFailureIsIgnoredWhileFrontendIsDisplayed() {
        let sut = makeSUT()
        sut.overlayState = WebFrontendOverlayState()
        sut.connectionState = .loaded

        sut.handleExternalAuthFailure(error: URLError(.notConnectedToInternet))

        XCTAssertEqual(sut.connectionState, .loaded)
        XCTAssertNil(sut.latestLoadError)
        XCTAssertNil(sut.emptyStateTimer)
    }

    func testExternalAuthFailureNeedingReauthenticationShowsReauthEmptyState() {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.handleExternalAuthFailure(error: TokenManager.TokenError.reauthenticationRequired)

        XCTAssertEqual(sut.connectionState, .authInvalid)
        XCTAssertEqual(overlayState.connectionState, .authInvalid)
        XCTAssertEqual(overlayState.emptyState?.style, .unauthenticated)
        XCTAssertNil(sut.emptyStateTimer)
        XCTAssertNil(sut.latestLoadError)
    }

    func testExternalAuthFailureKeepsAuthInvalid() {
        let sut = makeSUT()
        sut.overlayState = WebFrontendOverlayState()
        sut.connectionState = .authInvalid

        sut.handleExternalAuthFailure(error: URLError(.notConnectedToInternet))

        XCTAssertEqual(sut.connectionState, .authInvalid)
    }

    func testRepeatedExternalAuthFailuresDoNotPushBackTheEmptyState() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.handleExternalAuthFailure(error: URLError(.notConnectedToInternet))
        let armedTimer = sut.emptyStateTimer

        sut.handleExternalAuthFailure(error: URLError(.timedOut))

        XCTAssertTrue(armedTimer === sut.emptyStateTimer)
        XCTAssertEqual((sut.latestLoadError as? URLError)?.code, .timedOut)
    }

    func testExternalAuthFailureDoesNotReArmWhileEmptyStateIsShown() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.connectionState = .disconnected
        sut.showEmptyState()
        XCTAssertNotNil(overlayState.emptyState)

        sut.handleExternalAuthFailure(error: URLError(.notConnectedToInternet))

        XCTAssertNil(sut.emptyStateTimer)
    }

    func testUpdateFrontendConnectionStateClearsLatestLoadError() {
        let sut = makeSUT()
        sut.latestLoadError = URLError(.timedOut)

        sut.updateFrontendConnectionState(state: FrontEndConnectionState.connected.rawValue)

        XCTAssertNil(sut.latestLoadError)
    }

    func testDisconnectedRetryClearsFrontendCacheThenUsesResetFrontendAction() {
        let original = Current.websiteDataStoreHandler
        defer { Current.websiteDataStoreHandler = original }
        let handler = FakeWebsiteDataStoreHandler()
        Current.websiteDataStoreHandler = handler

        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        var resetCalled = false
        sut.overlayState = overlayState
        sut.connectionState = .disconnected
        sut.resetFrontendAction = { [weak sut] in
            resetCalled = true
            sut?.overlayState?.emptyState = nil
        }

        sut.showEmptyState()
        overlayState.emptyState?.retryAction()

        XCTAssertEqual(handler.cleanCacheCallCount, 1)
        XCTAssertEqual(handler.lastDataTypes, WebsiteDataStoreHandlerImpl.frontendAssetDataTypes)
        XCTAssertFalse(resetCalled, "retry must wait for cache clearing to finish before resetting")

        handler.invokePendingCompletion()

        XCTAssertTrue(resetCalled)
        XCTAssertNil(overlayState.emptyState)
    }

    func testMarkDisconnectedForHardReloadArmsTimer() {
        let sut = makeSUT()
        sut.overlayState = WebFrontendOverlayState()
        sut.updateFrontendConnectionState(state: FrontEndConnectionState.connected.rawValue)
        XCTAssertEqual(sut.connectionState, .connected)

        sut.markDisconnectedForHardReload()

        XCTAssertEqual(sut.connectionState, .disconnected)
        XCTAssertNotNil(sut.emptyStateTimer)
    }

    func testMarkDisconnectedForHardReloadKeepsAuthInvalid() {
        let sut = makeSUT()
        sut.connectionState = .authInvalid

        sut.markDisconnectedForHardReload()

        XCTAssertEqual(sut.connectionState, .authInvalid)
    }

    func testServerVersionDidChangeClearsFrontendAssetCacheForMatchingServer() {
        let original = Current.websiteDataStoreHandler
        defer { Current.websiteDataStoreHandler = original }
        let handler = FakeWebsiteDataStoreHandler()
        Current.websiteDataStoreHandler = handler

        let server = Server.fake()
        let sut = makeSUT(server: server)

        sut.serverVersionDidChange(Notification(
            name: HomeAssistantAPI.serverVersionDidChangeNotification,
            object: server
        ))

        XCTAssertEqual(handler.cleanCacheCallCount, 1)
        XCTAssertEqual(handler.lastDataTypes, WebsiteDataStoreHandlerImpl.frontendAssetDataTypes)
    }

    func testServerVersionDidChangeIgnoresChangesForOtherServers() {
        let original = Current.websiteDataStoreHandler
        defer { Current.websiteDataStoreHandler = original }
        let handler = FakeWebsiteDataStoreHandler()
        Current.websiteDataStoreHandler = handler

        let sut = makeSUT(server: .fake())

        sut.serverVersionDidChange(Notification(
            name: HomeAssistantAPI.serverVersionDidChangeNotification,
            object: Server.fake()
        ))

        XCTAssertEqual(handler.cleanCacheCallCount, 0)
    }

    func testFrontendAssetCacheCleanDecisionCleansWhenNeverCleaned() {
        XCTAssertTrue(WebsiteDataStoreHandlerImpl.shouldCleanFrontendAssetCache(
            lastCleanVersion: nil,
            currentVersion: "2026.9.3"
        ))
    }

    func testFrontendAssetCacheCleanDecisionSkipsWhenCleanedByTheSameVersion() {
        XCTAssertFalse(WebsiteDataStoreHandlerImpl.shouldCleanFrontendAssetCache(
            lastCleanVersion: "2026.9.3",
            currentVersion: "2026.9.3"
        ))
    }

    func testFrontendAssetCacheCleanDecisionCleansAfterAnAppUpdate() {
        XCTAssertTrue(WebsiteDataStoreHandlerImpl.shouldCleanFrontendAssetCache(
            lastCleanVersion: "2026.9.3",
            currentVersion: "2026.9.4"
        ))
    }

    func testServerErrorResponseDecisionShowsEmptyStateForProxyServerErrors() {
        for statusCode in [500, 502, 503, 521, 522, 523, 524] {
            let decision = WebViewController.decisionForMainFrameErrorResponse(
                statusCode: statusCode,
                responseURL: URL(string: "https://example.com/lovelace"),
                initialURL: nil,
                cfMitigated: nil
            )

            XCTAssertEqual(decision, .showEmptyState, "expected empty state for HTTP \(statusCode)")
        }
    }

    func testServerErrorResponseDecisionRedirectsNotFoundAndForbiddenToRoot() {
        for statusCode in [403, 404, 410] {
            let decision = WebViewController.decisionForMainFrameErrorResponse(
                statusCode: statusCode,
                responseURL: URL(string: "https://example.com/lovelace/removed"),
                initialURL: nil,
                cfMitigated: nil
            )

            XCTAssertEqual(decision, .redirectToRoot, "expected redirect to root for HTTP \(statusCode)")
        }
    }

    func testServerErrorResponseDecisionAllowsAuthAndRateLimitClientErrorsToRender() {
        for statusCode in [400, 401, 429] {
            let decision = WebViewController.decisionForMainFrameErrorResponse(
                statusCode: statusCode,
                responseURL: URL(string: "https://example.com/lovelace"),
                initialURL: nil,
                cfMitigated: nil
            )

            XCTAssertEqual(decision, .allow, "expected allow for HTTP \(statusCode)")
        }
    }

    func testNavigationErrorRedirectsToRootOnlyForMalformedURLs() {
        let redirecting: [Error] = [
            URLError(.badURL),
            URLError(.unsupportedURL),
            NSError(domain: "WebKitErrorDomain", code: 101),
        ]
        for error in redirecting {
            XCTAssertTrue(
                WebViewController.shouldRedirectToRootForNavigationError(error),
                "expected redirect for \(error)"
            )
        }

        let notRedirecting: [Error] = [
            URLError(.cannotConnectToHost),
            URLError(.notConnectedToInternet),
            URLError(.timedOut),
            URLError(.cancelled),
            NSError(domain: "WebKitErrorDomain", code: 102),
        ]
        for error in notRedirecting {
            XCTAssertFalse(
                WebViewController.shouldRedirectToRootForNavigationError(error),
                "expected no redirect for \(error)"
            )
        }
    }

    func testRootRedirectOutcomeLoadsRootWhenADifferentPageFailed() throws {
        let target = try XCTUnwrap(URL(string: "https://example.com/lovelace?external_auth=1"))
        let failed = try XCTUnwrap(URL(string: "https://example.com/lovelace/removed"))

        XCTAssertEqual(WebViewController.rootRedirectOutcome(target: target, failedURL: failed), .loadRoot(target))
        XCTAssertEqual(WebViewController.rootRedirectOutcome(target: target, failedURL: nil), .loadRoot(target))
    }

    func testRootRedirectOutcomeShowsEmptyStateWhenRootItselfFailed() throws {
        let target = try XCTUnwrap(URL(string: "https://example.com/lovelace?external_auth=1"))
        // Same page, different query - the root itself is the page that failed.
        let failed = try XCTUnwrap(URL(string: "https://example.com/lovelace"))

        XCTAssertEqual(
            WebViewController.rootRedirectOutcome(target: target, failedURL: failed),
            .showEmptyState(failedURL: failed)
        )
    }

    /// A configured `https://host` root (path "") and the canonical `https://host/` the redirect produces
    /// are the same page, so a failure at the root must stop rather than reload it forever.
    func testRootRedirectOutcomeShowsEmptyStateWhenCanonicalRootSpellingFailed() throws {
        let target = try XCTUnwrap(URL(string: "https://example.com?external_auth=1"))
        let failed = try XCTUnwrap(URL(string: "https://example.com/"))

        XCTAssertEqual(
            WebViewController.rootRedirectOutcome(target: target, failedURL: failed),
            .showEmptyState(failedURL: failed)
        )
    }

    func testMainFrameNotFoundResponseRedirectsToRootWithoutEmptyState() throws {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        sut.overlayState = WebFrontendOverlayState()
        var decision: WKNavigationResponsePolicy?

        try sut.webView(WKWebView(), decidePolicyFor: FakeNavigationResponse(statusCode: 404)) { decision = $0 }

        // The response is cancelled and no error screen is shown - the redirect takes over instead.
        XCTAssertEqual(decision, .cancel)
        XCTAssertNil(sut.overlayState?.emptyState)
    }

    func testProvisionalNavigationFailureForMalformedURLRedirectsInsteadOfShowingError() {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        sut.overlayState = WebFrontendOverlayState()

        sut.webView(WKWebView(), didFailProvisionalNavigation: nil, withError: URLError(.unsupportedURL))

        // The malformed-URL branch redirects to root rather than recording the error for the empty state.
        XCTAssertNil(sut.latestLoadError)
    }

    func testCommittedNavigationFailureForMalformedURLRedirectsInsteadOfShowingError() {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        sut.overlayState = WebFrontendOverlayState()

        sut.webView(WKWebView(), didFail: nil, withError: URLError(.badURL))

        XCTAssertNil(sut.latestLoadError)
    }

    func testRedirectToActiveURLRootLoadsTheFrontendRoot() async throws {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        sut.overlayState = WebFrontendOverlayState()
        let resolvedRoot = await sut.server.webviewURL()
        let root = try XCTUnwrap(resolvedRoot)

        sut.redirectToActiveURLRoot(failedURL: root.appendingPathComponent("lovelace/removed"))

        await waitUntil { sut.webView.url != nil }
        XCTAssertEqual(sut.webView.url?.host, root.host)
    }

    func testRedirectToActiveURLRootShowsEmptyStateWhenRootItselfFailed() async throws {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        let resolvedRoot = await sut.server.webviewURL()
        let root = try XCTUnwrap(resolvedRoot)

        sut.redirectToActiveURLRoot(failedURL: root)

        await waitUntil { overlayState.emptyState != nil }
        // The loop guard stopped us from navigating back into the page that just failed.
        XCTAssertNil(sut.webView.url)
    }

    func testServerErrorResponseDecisionAllowsCloudflareChallengeToRender() {
        let decision = WebViewController.decisionForMainFrameErrorResponse(
            statusCode: 503,
            responseURL: URL(string: "https://example.com/lovelace"),
            initialURL: nil,
            cfMitigated: "Challenge"
        )

        XCTAssertEqual(decision, .allow)
    }

    func testServerErrorResponseDecisionReloadsDefaultURLForRestoredPage() throws {
        let restoredURL = try XCTUnwrap(URL(string: "https://example.com/history"))

        for statusCode in [404, 500] {
            let decision = WebViewController.decisionForMainFrameErrorResponse(
                statusCode: statusCode,
                responseURL: restoredURL,
                initialURL: restoredURL,
                cfMitigated: nil
            )

            XCTAssertEqual(decision, .reloadDefaultURL, "expected reload for restored page on HTTP \(statusCode)")
        }
    }

    func testServerErrorLoadErrorCarriesFailingURL() throws {
        let url = try XCTUnwrap(URL(string: "https://example.com/lovelace"))

        let error = WebViewController.serverErrorLoadError(for: url)

        XCTAssertEqual(error.code, .badServerResponse)
        XCTAssertEqual(error.failingURL, url)
    }

    func testInterceptedServerErrorMarksDisconnectedFromReadyOrUnknownStates() {
        for current in [FrontEndConnectionState.connected, .loaded, .disconnected, .unknown] {
            let resolved = WebViewController.connectionStateForInterceptedServerError(current: current)

            XCTAssertEqual(resolved, .disconnected, "expected disconnected when current is \(current)")
        }
    }

    func testInterceptedServerErrorPreservesAuthInvalid() {
        let resolved = WebViewController.connectionStateForInterceptedServerError(current: .authInvalid)

        XCTAssertEqual(resolved, .authInvalid)
    }

    func testHandledServerErrorResponseSuppressesFollowUpProvisionalFailure() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.didHandleServerErrorResponse = true
        sut.latestLoadError = URLError(.badServerResponse)

        sut.webView(WKWebView(), didFailProvisionalNavigation: nil, withError: URLError(.timedOut))

        XCTAssertFalse(sut.didHandleServerErrorResponse)
        XCTAssertEqual((sut.latestLoadError as? URLError)?.code, .badServerResponse)
    }

    func testShowReAuthPopupMarksAuthInvalidAndShowsReauthEmptyState() {
        let server = Server.fake()
        let sut = makeSUT(server: server)
        sut.webView = WKWebView(frame: .zero)
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.showReAuthPopup(serverId: server.identifier.rawValue, code: 401)

        XCTAssertEqual(sut.connectionState, .authInvalid)
        XCTAssertEqual(overlayState.connectionState, .authInvalid)
        XCTAssertEqual(overlayState.emptyState?.style, .unauthenticated)
    }

    func testShowReAuthPopupIgnoresEventsForOtherServers() {
        let sut = makeSUT(server: .fake())
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.showReAuthPopup(serverId: Server.fake().identifier.rawValue, code: 401)

        XCTAssertEqual(sut.connectionState, .unknown)
        XCTAssertNil(overlayState.emptyState)
    }

    func testUnauthenticatedOnboardingStateShowsReauthEmptyState() async {
        let server = Server.fake()
        let sut = makeSUT(server: server)
        sut.webView = WKWebView(frame: .zero)
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.onboardingStateDidChange(to: .needed(.unauthenticated(server.identifier.rawValue, 401)))

        await waitUntil { sut.connectionState == .authInvalid }
        XCTAssertEqual(overlayState.emptyState?.style, .unauthenticated)
    }

    // MARK: - Client certificate (mTLS)

    /// A certificate problem is a dead end for retries and re-authentication alike, so it wins over the
    /// connection state; only a deliberate log out still reads as "log back in".
    func testEmptyStateStyleUsesClientCertificateVariantsWhenAnIssueIsRecorded() {
        let sut = makeSUT()

        sut.clientCertificateIssue = .required
        XCTAssertEqual(sut.emptyStateStyle(for: .disconnected), .clientCertificateRequired)
        XCTAssertEqual(sut.emptyStateStyle(for: .authInvalid), .clientCertificateRequired)

        sut.clientCertificateIssue = .rejected
        XCTAssertEqual(sut.emptyStateStyle(for: .disconnected), .clientCertificateRejected)

        sut.didLogOut = true
        XCTAssertEqual(sut.emptyStateStyle(for: .disconnected), .loggedOut)
    }

    func testClientCertificateIssueDependsOnWhetherTheDeviceHasACertificate() {
        for code in [URLError.Code.clientCertificateRequired, .clientCertificateRejected] {
            XCTAssertEqual(
                WebViewController.clientCertificateIssue(
                    for: URLError(code),
                    receivedClientCertificateChallenge: false,
                    hasClientCertificate: false
                ),
                .required,
                "expected a missing certificate to be required for \(code)"
            )
            XCTAssertEqual(
                WebViewController.clientCertificateIssue(
                    for: URLError(code),
                    receivedClientCertificateChallenge: false,
                    hasClientCertificate: true
                ),
                .rejected,
                "expected a configured certificate to be rejected for \(code)"
            )
        }
    }

    /// A dropped handshake or a cancelled challenge is only a certificate problem when the server actually
    /// asked for a certificate on this navigation; otherwise it stays the connectivity failure it looks like.
    func testClientCertificateIssueForHandshakeFailuresRequiresAChallenge() {
        for code in [URLError.Code.secureConnectionFailed, .networkConnectionLost, .userCancelledAuthentication] {
            XCTAssertEqual(
                WebViewController.clientCertificateIssue(
                    for: URLError(code),
                    receivedClientCertificateChallenge: true,
                    hasClientCertificate: true
                ),
                .rejected
            )
            XCTAssertNil(WebViewController.clientCertificateIssue(
                for: URLError(code),
                receivedClientCertificateChallenge: false,
                hasClientCertificate: true
            ))
        }
    }

    /// WebKit hands failures over as plain `Error`s; one carried as an `NSError` in `NSURLErrorDomain`
    /// has to classify exactly like its `URLError` counterpart.
    func testClientCertificateIssueClassifiesNSURLErrorDomainErrors() {
        let error = NSError(domain: NSURLErrorDomain, code: URLError.Code.clientCertificateRequired.rawValue)

        XCTAssertEqual(
            WebViewController.clientCertificateIssue(
                for: error,
                receivedClientCertificateChallenge: false,
                hasClientCertificate: false
            ),
            .required
        )
        XCTAssertNil(WebViewController.clientCertificateIssue(
            for: NSError(domain: NSCocoaErrorDomain, code: URLError.Code.clientCertificateRequired.rawValue),
            receivedClientCertificateChallenge: true,
            hasClientCertificate: false
        ))
    }

    func testClientCertificateIssueIgnoresUnrelatedErrors() {
        XCTAssertNil(WebViewController.clientCertificateIssue(
            for: URLError(.timedOut),
            receivedClientCertificateChallenge: true,
            hasClientCertificate: true
        ))
        XCTAssertNil(WebViewController.clientCertificateIssue(
            for: NSError(domain: "Test", code: 1),
            receivedClientCertificateChallenge: true,
            hasClientCertificate: false
        ))
    }

    func testClientCertificateRefusalNeedsA400AndAChallenge() {
        XCTAssertTrue(WebViewController.isClientCertificateRefusal(
            statusCode: 400,
            receivedClientCertificateChallenge: true
        ))
        XCTAssertFalse(WebViewController.isClientCertificateRefusal(
            statusCode: 400,
            receivedClientCertificateChallenge: false
        ))
        XCTAssertFalse(WebViewController.isClientCertificateRefusal(
            statusCode: 403,
            receivedClientCertificateChallenge: true
        ))
    }

    func testProvisionalNavigationFailureOverClientCertificateShowsCertificateEmptyState() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.webView(WKWebView(), didFailProvisionalNavigation: nil, withError: URLError(.clientCertificateRequired))

        XCTAssertEqual(sut.clientCertificateIssue, .required)
        XCTAssertEqual(overlayState.emptyState?.style, .clientCertificateRequired)
    }

    // MARK: - Untrusted server certificate

    /// Until the server's certificate is trusted the handshake never gets as far as a client certificate
    /// challenge, so trusting it comes before any client certificate problem; a log out still wins.
    func testEmptyStateStylePrefersTheUntrustedServerCertificate() {
        let sut = makeSUT()

        sut.untrustedServerTrust = UntrustedServerCertificateFixture.makeTrust()
        XCTAssertEqual(sut.emptyStateStyle(for: .disconnected), .serverCertificateUntrusted)

        sut.clientCertificateIssue = .required
        XCTAssertEqual(sut.emptyStateStyle(for: .disconnected), .serverCertificateUntrusted)

        sut.didLogOut = true
        XCTAssertEqual(sut.emptyStateStyle(for: .disconnected), .loggedOut)
    }

    func testProvisionalNavigationFailureOverAnUntrustedCertificateOffersToTrustIt() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.webView(
            WKWebView(),
            didFailProvisionalNavigation: nil,
            withError: UntrustedServerCertificateFixture.makeError()
        )

        XCTAssertNotNil(sut.untrustedServerTrust)
        XCTAssertNil(sut.clientCertificateIssue)
        XCTAssertEqual(overlayState.emptyState?.style, .serverCertificateUntrusted)
    }

    func testTrustingTheServerCertificateStoresAnExceptionAndClearsTheEmptyState() throws {
        let server = Server.fake()
        let sut = makeSUT(server: server)
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.webView(
            WKWebView(),
            didFailProvisionalNavigation: nil,
            withError: UntrustedServerCertificateFixture.makeError()
        )
        XCTAssertFalse(server.info.connection.securityExceptions.hasExceptions)

        try sut.trustServerCertificate(XCTUnwrap(sut.untrustedServerTrust))

        XCTAssertTrue(server.info.connection.securityExceptions.hasExceptions)
        XCTAssertNil(sut.untrustedServerTrust)
        XCTAssertNil(overlayState.emptyState)
    }

    /// Every automatic load of the same address would fail over the certificate again and put the loader
    /// back over the empty state, so they wait for the user; another address, or no certificate problem,
    /// loads as usual.
    func testAutomaticLoadsWaitOnACertificateIssueForTheSameAddress() throws {
        let error = UntrustedServerCertificateFixture.makeError()
        let sameServer = try XCTUnwrap(URL(string: "https://untrusted.example.com:8123/lovelace/0"))
        let otherServer = try XCTUnwrap(URL(string: "https://other.example.com:8123/"))

        XCTAssertTrue(WebViewController.isHeldByCertificateIssue(
            loading: sameServer,
            hasCertificateIssue: true,
            certificateSettingsChanged: false,
            latestLoadError: error
        ))
        XCTAssertFalse(WebViewController.isHeldByCertificateIssue(
            loading: otherServer,
            hasCertificateIssue: true,
            certificateSettingsChanged: false,
            latestLoadError: error
        ))
        XCTAssertFalse(WebViewController.isHeldByCertificateIssue(
            loading: sameServer,
            hasCertificateIssue: false,
            certificateSettingsChanged: false,
            latestLoadError: error
        ))
        XCTAssertFalse(WebViewController.isHeldByCertificateIssue(
            loading: sameServer,
            hasCertificateIssue: true,
            certificateSettingsChanged: false,
            latestLoadError: URLError(.clientCertificateRequired)
        ))
        XCTAssertFalse(WebViewController.isHeldByCertificateIssue(
            loading: sameServer,
            hasCertificateIssue: true,
            certificateSettingsChanged: true,
            latestLoadError: error
        ))
    }

    /// A certificate trusted or imported elsewhere (Settings, another window) may fix the problem, so loads
    /// stop waiting on it once the server's certificates changed.
    func testCertificateSettingsChangesAreNoticed() throws {
        let server = Server.fake()
        let sut = makeSUT(server: server)
        XCTAssertFalse(sut.certificateSettingsChangedSinceIssue)

        sut.untrustedServerTrust = UntrustedServerCertificateFixture.makeTrust()
        XCTAssertFalse(sut.certificateSettingsChangedSinceIssue)

        server.update { $0.connection.clientCertificate = ClientCertificate(
            keychainIdentifier: "id",
            displayName: "Test"
        ) }
        XCTAssertTrue(sut.certificateSettingsChangedSinceIssue)

        sut.clientCertificateIssue = .required
        XCTAssertFalse(sut.certificateSettingsChangedSinceIssue)
        server.update { $0.connection.securityExceptions.add(for: UntrustedServerCertificateFixture.makeTrust()) }
        XCTAssertTrue(sut.certificateSettingsChangedSinceIssue)
    }

    /// Once the page's response arrived the handshake is over, so a connection lost later is not the server
    /// turning down a certificate.
    func testCommittedNavigationForgetsTheClientCertificateChallenge() {
        let sut = makeSUT()
        sut.didReceiveClientCertificateChallenge = true

        sut.webView(WKWebView(), didCommit: nil)

        XCTAssertFalse(sut.didReceiveClientCertificateChallenge)
    }

    func testKioskAutoReloadWaitsOnACertificateIssue() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.untrustedServerTrust = UntrustedServerCertificateFixture.makeTrust()
        sut.connectionState = .disconnected
        sut.showEmptyState()

        sut.performKioskAutoReload()

        XCTAssertEqual(overlayState.emptyState?.style, .serverCertificateUntrusted)
    }

    /// The alert's Trust trusts the certificate it showed; one that replaced it while the alert was open was
    /// never shown to the user, so it is left alone.
    func testTrustingACertificateThatIsNoLongerPendingIsIgnored() {
        let server = Server.fake()
        let sut = makeSUT(server: server)
        let shownTrust = UntrustedServerCertificateFixture.makeTrust()
        sut.untrustedServerTrust = UntrustedServerCertificateFixture.makeTrust()

        sut.trustServerCertificate(shownTrust)

        XCTAssertFalse(server.info.connection.securityExceptions.hasExceptions)
        XCTAssertNotNil(sut.untrustedServerTrust)
    }

    /// A later failure for another reason replaces the pending certificate, so the screen never offers to trust
    /// a certificate from an earlier load.
    func testALaterFailureForAnotherReasonClearsThePendingCertificate() {
        let sut = makeSUT()
        sut.webView(
            WKWebView(),
            didFailProvisionalNavigation: nil,
            withError: UntrustedServerCertificateFixture.makeError()
        )
        XCTAssertNotNil(sut.untrustedServerTrust)

        sut.webView(WKWebView(), didFailProvisionalNavigation: nil, withError: URLError(.timedOut))

        XCTAssertNil(sut.untrustedServerTrust)
    }

    func testTrustAlertShowsTheCertificateAndBothChoices() throws {
        let sut = makeSUT()
        XCTAssertNil(sut.makeServerCertificateTrustAlert())
        let trust = UntrustedServerCertificateFixture.makeTrust()
        sut.latestLoadError = UntrustedServerCertificateFixture.makeError(trust: trust)
        sut.untrustedServerTrust = trust

        let alert = try XCTUnwrap(sut.makeServerCertificateTrustAlert())

        XCTAssertEqual(alert.title, L10n.Onboarding.ConnectionTestResult.CertificateError.title)
        XCTAssertEqual(
            alert.message,
            try ServerCertificateTrustMessage.make(reasons: [XCTUnwrap(sut.latestLoadError)], trust: trust)
        )
        XCTAssertEqual(alert.actions.map(\.title), [
            L10n.Onboarding.ConnectionTestResult.CertificateError.actionTrust,
            L10n.Onboarding.ConnectionTestResult.CertificateError.actionDontTrust,
        ])
        XCTAssertEqual(alert.actions.map(\.style), [.destructive, .cancel])
    }

    /// Trusting the server's certificate comes first: until it is trusted, the server never gets to ask for a
    /// client certificate.
    func testCertificateActionAsksToTrustTheServerCertificateFirst() async throws {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        let window = try hostInWindow(sut)
        defer { window.isHidden = true }
        sut.clientCertificateIssue = .required
        sut.untrustedServerTrust = UntrustedServerCertificateFixture.makeTrust()

        sut.resolveCertificateIssue()

        await waitUntil { sut.presentedViewController != nil }
        XCTAssertTrue(sut.presentedViewController is UIAlertController)
        sut.presentedViewController?.dismiss(animated: false)
    }

    func testCertificateActionImportsAClientCertificateOnceTheServerIsTrusted() async throws {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        let window = try hostInWindow(sut)
        defer { window.isHidden = true }
        sut.clientCertificateIssue = .required

        sut.resolveCertificateIssue()

        await waitUntil { sut.presentedViewController != nil }
        XCTAssertNotNil(sut.presentedViewController)
        XCTAssertFalse(sut.presentedViewController is UIAlertController)
        sut.presentedViewController?.dismiss(animated: false)
    }

    private func hostInWindow(_ sut: WebViewController) throws -> UIWindow {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = sut
        window.makeKeyAndVisible()
        return window
    }

    /// Other failures never ask to trust anything, so no certificate can be trusted by accident.
    func testUnrelatedFailuresDoNotOfferToTrustACertificate() {
        let sut = makeSUT()

        sut.webView(WKWebView(), didFailProvisionalNavigation: nil, withError: URLError(.serverCertificateUntrusted))
        sut.webView(WKWebView(), didFailProvisionalNavigation: nil, withError: URLError(.timedOut))

        XCTAssertNil(sut.untrustedServerTrust)
    }

    func testProvisionalNavigationFailureWithAConfiguredCertificateShowsRejectedEmptyState() {
        let sut = makeSUT(server: .fake(update: { info in
            info.connection.clientCertificate = ClientCertificate(keychainIdentifier: "id", displayName: "Test")
        }))
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.webView(WKWebView(), didFailProvisionalNavigation: nil, withError: URLError(.clientCertificateRejected))

        XCTAssertEqual(sut.clientCertificateIssue, .rejected)
        XCTAssertEqual(overlayState.emptyState?.style, .clientCertificateRejected)
    }

    func testProvisionalNavigationFailureWithoutCertificateProblemKeepsDisconnectedEmptyState() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.webView(WKWebView(), didFailProvisionalNavigation: nil, withError: URLError(.timedOut))

        XCTAssertNil(sut.clientCertificateIssue)
        XCTAssertEqual(overlayState.emptyState?.style, .disconnected)
    }

    /// The token request goes through the app's own session, so the certificate problem there only
    /// shows in the error code.
    func testExternalAuthFailureOverClientCertificateRecordsIssue() {
        let sut = makeSUT()
        sut.overlayState = WebFrontendOverlayState()

        sut.handleExternalAuthFailure(error: URLError(.clientCertificateRequired))

        XCTAssertEqual(sut.clientCertificateIssue, .required)
        XCTAssertNotNil(sut.emptyStateTimer)
    }

    func testExternalAuthFailureOverClientCertificateSwapsAnEmptyStateAlreadyShowing() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.connectionState = .disconnected
        sut.showEmptyState()
        XCTAssertEqual(overlayState.emptyState?.style, .disconnected)

        sut.handleExternalAuthFailure(error: URLError(.clientCertificateRequired))

        XCTAssertEqual(overlayState.emptyState?.style, .clientCertificateRequired)
    }

    func testHideEmptyStateClearsClientCertificateIssue() {
        let sut = makeSUT()
        sut.overlayState = WebFrontendOverlayState()
        sut.clientCertificateIssue = .rejected

        sut.hideEmptyState()

        XCTAssertNil(sut.clientCertificateIssue)
    }

    func testFinishedNavigationClearsClientCertificateIssue() {
        let sut = makeSUT()
        // Finishing a navigation applies the web view settings, so it needs a real web view.
        sut.webView = WKWebView(frame: .zero)
        sut.overlayState = WebFrontendOverlayState()
        sut.clientCertificateIssue = .required

        sut.webView(WKWebView(), didFinish: nil)

        XCTAssertNil(sut.clientCertificateIssue)
    }

    func testClientCertificateChallengeIsRememberedUntilTheNextNavigationStarts() {
        let sut = makeSUT()
        sut.overlayState = WebFrontendOverlayState()
        var disposition: URLSession.AuthChallengeDisposition?

        sut.webView(WKWebView(), didReceive: clientCertificateChallenge()) { result, _ in
            disposition = result
        }

        XCTAssertTrue(sut.didReceiveClientCertificateChallenge)
        // Without a certificate the challenge is left to the default handling, which is what fails later.
        XCTAssertEqual(disposition, .performDefaultHandling)

        sut.webView(WKWebView(), didStartProvisionalNavigation: nil)

        XCTAssertFalse(sut.didReceiveClientCertificateChallenge)
    }

    func testFailedNavigationOverClientCertificateShowsCertificateEmptyState() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.webView(WKWebView(), didFail: nil, withError: URLError(.clientCertificateRequired))

        XCTAssertEqual(sut.clientCertificateIssue, .required)
        XCTAssertEqual(overlayState.emptyState?.style, .clientCertificateRequired)
    }

    /// nginx answers 400 instead of failing the handshake, so the refusal has to be taken over from
    /// the response: cancel the page and show the certificate empty state in its place.
    func testClientCertificateRefusalCancelsTheNavigationAndShowsCertificateEmptyState() throws {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.didReceiveClientCertificateChallenge = true
        let url = try XCTUnwrap(URL(string: "https://example.com/lovelace"))
        var decision: WKNavigationResponsePolicy?

        let handled = sut.handleClientCertificateRefusalIfNeeded(statusCode: 400, responseURL: url) {
            decision = $0
        }

        XCTAssertTrue(handled)
        XCTAssertEqual(decision, .cancel)
        XCTAssertTrue(sut.didHandleServerErrorResponse)
        XCTAssertEqual(sut.clientCertificateIssue, .required)
        XCTAssertEqual(sut.connectionState, .disconnected)
        XCTAssertEqual((sut.latestLoadError as? URLError)?.failingURL, url)
        XCTAssertEqual(overlayState.emptyState?.style, .clientCertificateRequired)
    }

    /// A connection that already failed over the certificate is reused without a new handshake, so a
    /// known problem stands in for the challenge the reused connection never repeats.
    func testClientCertificateRefusalIsRecognisedFromAKnownIssueWithoutANewChallenge() {
        let sut = makeSUT(server: .fake(update: { info in
            info.connection.clientCertificate = ClientCertificate(keychainIdentifier: "id", displayName: "Test")
        }))
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.clientCertificateIssue = .rejected

        let handled = sut.handleClientCertificateRefusalIfNeeded(statusCode: 400, responseURL: nil) { _ in }

        XCTAssertTrue(handled)
        XCTAssertEqual(overlayState.emptyState?.style, .clientCertificateRejected)
    }

    func testErrorResponsesThatAreNotCertificateRefusalsAreLeftToTheRegularHandling() {
        let sut = makeSUT()
        sut.overlayState = WebFrontendOverlayState()
        var decisions = [WKNavigationResponsePolicy]()

        // A 400 without a challenge is the frontend's own answer, not the proxy's.
        XCTAssertFalse(sut.handleClientCertificateRefusalIfNeeded(statusCode: 400, responseURL: nil) {
            decisions.append($0)
        })
        sut.didReceiveClientCertificateChallenge = true
        XCTAssertFalse(sut.handleClientCertificateRefusalIfNeeded(statusCode: 503, responseURL: nil) {
            decisions.append($0)
        })

        XCTAssertTrue(decisions.isEmpty)
        XCTAssertNil(sut.clientCertificateIssue)
        XCTAssertNil(sut.overlayState?.emptyState)
    }

    func testMainFrameCertificateRefusalResponseIsReplacedByTheCertificateEmptyState() throws {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.didReceiveClientCertificateChallenge = true
        var decision: WKNavigationResponsePolicy?

        try sut.webView(WKWebView(), decidePolicyFor: FakeNavigationResponse(statusCode: 400)) { decision = $0 }

        XCTAssertEqual(decision, .cancel)
        XCTAssertTrue(sut.lastNavigationWasServerError)
        XCTAssertEqual(overlayState.emptyState?.style, .clientCertificateRequired)
    }

    /// The frontend's own 400s keep rendering as pages; only a refusal behind a certificate challenge is
    /// taken over.
    func testMainFrameClientErrorResponseWithoutAChallengeStillRenders() throws {
        let sut = makeSUT()
        sut.overlayState = WebFrontendOverlayState()
        var decision: WKNavigationResponsePolicy?

        try sut.webView(WKWebView(), decidePolicyFor: FakeNavigationResponse(statusCode: 400)) { decision = $0 }

        XCTAssertEqual(decision, .allow)
        XCTAssertNil(sut.clientCertificateIssue)
        XCTAssertNil(sut.overlayState?.emptyState)
    }

    /// A scripted `focus()` raises the keyboard only while the web view holds keyboard focus.
    func testMakeWebViewFirstResponderGivesTheWebViewKeyboardFocus() throws {
        let sut = makeSUT()
        let webView = WKWebView(frame: sut.view.bounds)
        sut.webView = webView
        sut.view.addSubview(webView)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = sut
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        sut.makeWebViewFirstResponder()

        XCTAssertTrue(webView.containsFirstResponder)
    }

    func testPresentClientCertificateImportPresentsTheImportSheet() async throws {
        let sut = makeSUT()
        // Attaching to a window changes traits, which the controller forwards to its web view.
        sut.webView = WKWebView(frame: .zero)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = sut
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        sut.presentClientCertificateImport()

        await waitUntil { sut.presentedViewController != nil }
        XCTAssertEqual(sut.presentedViewController?.modalPresentationStyle, .formSheet)
        sut.presentedViewController?.dismiss(animated: false)
    }

    /// The post-onboarding notification prompt is a system sheet at the medium detent, which keeps it
    /// clear of the safe area and any vertical bar like every other sheet.
    func testShowNotificationPermissionRequestPresentsAMediumSheet() async throws {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = sut
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        sut.showNotificationPermissionRequest()

        await waitUntil { sut.presentedViewController != nil }
        let sheet = try XCTUnwrap(sut.presentedViewController?.sheetPresentationController)
        XCTAssertEqual(sheet.detents, [.medium()])
        XCTAssertTrue(sheet.prefersGrabberVisible)
        sut.presentedViewController?.dismiss(animated: false)
    }

    /// Mac Catalyst has no sheet detents, so the prompt is a form sheet there.
    func testShowNotificationPermissionRequestIsAFormSheetOnCatalyst() async throws {
        let wasCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = wasCatalyst }
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = sut
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        sut.showNotificationPermissionRequest()

        await waitUntil { sut.presentedViewController != nil }
        XCTAssertEqual(sut.presentedViewController?.modalPresentationStyle, .formSheet)
        sut.presentedViewController?.dismiss(animated: false)
    }

    /// The debug screen offers the shake toggle from the controller's own traits rather than the
    /// device: a pad-sized window hides it even on a phone, and a phone-sized one shows it.
    func testShakeDisclaimerToggleFollowsTheControllersIdiom() {
        let sut = makeSUT()
        // Trait changes are forwarded to the web view, so it needs a real one.
        sut.webView = WKWebView(frame: .zero)
        let parent = UIViewController()
        parent.addChild(sut)
        parent.view.addSubview(sut.view)
        sut.didMove(toParent: parent)

        parent.setOverrideTraitCollection(UITraitCollection(userInterfaceIdiom: .pad), forChild: sut)
        XCTAssertFalse(sut.showsShakeDisclaimerToggle)

        parent.setOverrideTraitCollection(UITraitCollection(userInterfaceIdiom: .phone), forChild: sut)
        XCTAssertTrue(sut.showsShakeDisclaimerToggle)
    }

    func testOpenDebugPresentsTheDebugScreen() async throws {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = sut
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        sut.openDebug()

        await waitUntil { sut.presentedViewController != nil }
        XCTAssertNotNil(sut.presentedViewController)
        sut.presentedViewController?.dismiss(animated: false)
    }

    func testImportedClientCertificateIsStoredAndTheFrontendReloads() {
        let server = Server.fake()
        let sut = makeSUT(server: server)
        // Reloading goes through the web view, so it needs a real one.
        sut.webView = WKWebView(frame: .zero)
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.clientCertificateIssue = .required
        sut.connectionState = .disconnected
        sut.showEmptyState()
        XCTAssertEqual(overlayState.emptyState?.style, .clientCertificateRequired)
        let certificate = ClientCertificate(keychainIdentifier: "id", displayName: "Test")

        sut.makeClientCertificateImportView().onImport(certificate)

        XCTAssertEqual(server.info.connection.clientCertificate, certificate)
        XCTAssertNil(sut.clientCertificateIssue)
        XCTAssertEqual(sut.connectionState, .unknown)
        XCTAssertEqual(overlayState.connectionState, .unknown)
        XCTAssertNil(overlayState.emptyState)
    }

    func testCancellingClientCertificateImportKeepsTheEmptyState() {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.clientCertificateIssue = .required
        sut.connectionState = .disconnected
        sut.showEmptyState()

        sut.makeClientCertificateImportView().onCancel()

        XCTAssertEqual(sut.clientCertificateIssue, .required)
        XCTAssertEqual(overlayState.emptyState?.style, .clientCertificateRequired)
    }

    private func clientCertificateChallenge() -> URLAuthenticationChallenge {
        URLAuthenticationChallenge(
            protectionSpace: URLProtectionSpace(
                host: "example.com",
                port: 443,
                protocol: "https",
                realm: nil,
                authenticationMethod: NSURLAuthenticationMethodClientCertificate
            ),
            proposedCredential: nil,
            previousFailureCount: 0,
            failureResponse: nil,
            error: nil,
            sender: FakeChallengeSender()
        )
    }

    func testRestoredURLRebuildsSavedPathOntoLiveBaseIgnoringSavedHost() throws {
        // A path saved on the internal base is restored against whatever base is active now (e.g. remote
        // UI), so only path/query/fragment carry over -- never the host.
        let restored = try WebViewController.restoredURL(
            base: XCTUnwrap(URL(string: "https://remote.example.com:8123")),
            relativePath: "/lovelace/kitchen"
        )

        XCTAssertEqual(restored, URL(string: "https://remote.example.com:8123/lovelace/kitchen"))
    }

    func testRestoredURLPreservesQueryAndFragment() throws {
        let restored = try WebViewController.restoredURL(
            base: XCTUnwrap(URL(string: "http://homeassistant.local:8123")),
            relativePath: "/history?back=1#anchor"
        )

        XCTAssertEqual(restored, URL(string: "http://homeassistant.local:8123/history?back=1#anchor"))
    }

    func testRestoredURLHandlesRootPath() throws {
        let restored = try WebViewController.restoredURL(
            base: XCTUnwrap(URL(string: "http://homeassistant.local:8123")),
            relativePath: "/"
        )

        XCTAssertEqual(restored, URL(string: "http://homeassistant.local:8123/"))
    }

    /// SwiftUI defers status-bar appearance to the embedded controller, so the UIKit override must
    /// resolve the kiosk hide-status-bar and full-screen settings itself.
    func testPrefersStatusBarHiddenTracksKioskAndFullScreenSettings() throws {
        let previousDatabase = Current.database
        let previousKiosk = Current.kiosk
        let previousSensors = Current.sensors
        let previousFullScreen = Current.settingsStore.fullScreen
        defer {
            Current.database = previousDatabase
            Current.kiosk = previousKiosk
            Current.sensors = previousSensors
            Current.settingsStore.fullScreen = previousFullScreen
        }
        Current.sensors = SensorContainer()

        let database = try DatabaseQueue()
        try KioskSettingsTable().createIfNeeded(database: database)
        Current.database = { database }
        Current.settingsStore.fullScreen = false

        func setKiosk(enabled: Bool, hideStatusBar: Bool) throws {
            try database.write { db in
                try KioskSettings(enabled: enabled, hideStatusBar: hideStatusBar).insert(db, onConflict: .replace)
            }
            Current.kiosk = KioskModeManager()
        }

        let sut = makeSUT()

        try setKiosk(enabled: true, hideStatusBar: true)
        XCTAssertTrue(sut.prefersStatusBarHidden)

        try setKiosk(enabled: true, hideStatusBar: false)
        XCTAssertFalse(sut.prefersStatusBarHidden)

        try setKiosk(enabled: false, hideStatusBar: true)
        XCTAssertFalse(sut.prefersStatusBarHidden)

        Current.settingsStore.fullScreen = true
        XCTAssertTrue(sut.prefersStatusBarHidden)
    }

    /// Hiding the status bar leaves no room for a themed strip to fill, whichever setting asked for it.
    func testThemedStatusBarStripIsDroppedWhenKioskHidesTheStatusBar() async throws {
        let previousDatabase = Current.database
        let previousKiosk = Current.kiosk
        let previousSensors = Current.sensors
        let previousFullScreen = Current.settingsStore.fullScreen
        let previousBelowStatusBar = Current.settingsStore.webViewAlwaysBelowStatusBar
        defer {
            Current.database = previousDatabase
            Current.kiosk = previousKiosk
            Current.sensors = previousSensors
            Current.settingsStore.fullScreen = previousFullScreen
            Current.settingsStore.webViewAlwaysBelowStatusBar = previousBelowStatusBar
        }
        Current.sensors = SensorContainer()

        let database = try DatabaseQueue()
        try KioskSettingsTable().createIfNeeded(database: database)
        Current.database = { database }
        Current.settingsStore.fullScreen = false
        Current.settingsStore.webViewAlwaysBelowStatusBar = true

        func setKiosk(hideStatusBar: Bool) throws {
            try database.write { db in
                try KioskSettings(enabled: true, hideStatusBar: hideStatusBar).insert(db, onConflict: .replace)
            }
        }

        try setKiosk(hideStatusBar: false)
        Current.kiosk = KioskModeManager()

        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.setupKioskModeObservation()
        sut.updateThemedStatusBar()
        await waitUntil { overlayState.statusBarColor != nil }

        try setKiosk(hideStatusBar: true)
        await waitUntil { overlayState.statusBarColor == nil }
    }

    func testCurrentPageURLIsNilBeforeAnyPageLoads() {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)

        XCTAssertNil(sut.currentPageURL)
    }

    func testCurrentPageURLDropsExternalAuthQueryItem() async throws {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        let baseURL = try XCTUnwrap(URL(string: "https://home.local/lovelace/0?external_auth=1&edit=1"))

        sut.webView.loadHTMLString("<html></html>", baseURL: baseURL)
        await waitUntil { sut.webView.url != nil }

        XCTAssertEqual(sut.currentPageURL?.absoluteString, "https://home.local/lovelace/0?edit=1")
    }

    func testOpeningTheCurrentPageOutsideTheAppDoesNothingBeforeAnyPageLoads() {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)

        sut.openInBrowser()
        sut.openServerInSafari()

        XCTAssertNil(sut.currentPageURL)
    }

    func testOpenPanelNavigatesThroughFrontendWithRetries() throws {
        let sut = makeSUT(server: .fake { $0.version = .canNavigateMoreInfoDialogThroughFrontend })
        let messageHandler = MockWebViewExternalMessageHandler()
        sut.webViewExternalMessageHandler = messageHandler
        sut.webView = WKWebView(frame: .zero)

        try sut.openPanel(XCTUnwrap(URL(string: "https://home.local/?more-info-entity-id=binary_sensor.front_door")))
        messageHandler.sendExternalBusCommandWithRetryCompletion?(true)

        XCTAssertEqual(messageHandler.sendExternalBusCommandWithRetryCommand, .navigate)
        XCTAssertEqual(
            messageHandler.sendExternalBusCommandWithRetryPayload?["path"] as? String,
            "/?more-info-entity-id=binary_sensor.front_door"
        )
        XCTAssertFalse(messageHandler.sendExternalBusCalled)
        XCTAssertNil(sut.webView.url)
    }

    func testOpenPanelLoadsURLWhenFrontendNeverAcceptsNavigation() async throws {
        let sut = makeSUT(server: .fake { $0.version = .canNavigateMoreInfoDialogThroughFrontend })
        let messageHandler = MockWebViewExternalMessageHandler()
        sut.webViewExternalMessageHandler = messageHandler
        sut.webView = WKWebView(frame: .zero)
        let url = try XCTUnwrap(URL(string: "https://home.local/?more-info-entity-id=binary_sensor.front_door"))

        sut.openPanel(url)
        messageHandler.sendExternalBusCommandWithRetryCompletion?(false)

        await waitUntil { sut.webView.url == url }
        XCTAssertEqual(sut.webView.url, url)
    }

    func testCurrentPageURLDropsTheQueryWhenOnlyExternalAuthWasPresent() async throws {
        let sut = makeSUT()
        sut.webView = WKWebView(frame: .zero)
        let baseURL = try XCTUnwrap(URL(string: "https://home.local/lovelace/0?external_auth=1"))

        sut.webView.loadHTMLString("<html></html>", baseURL: baseURL)
        await waitUntil { sut.webView.url != nil }

        XCTAssertEqual(sut.currentPageURL?.absoluteString, "https://home.local/lovelace/0")
    }

    /// Multi-window: Settings has to reach the coordinator of the window this web view is in, not the one
    /// that registered last (which is what the app-wide coordinator resolves to).
    func testShowSettingsGoesToTheCoordinatorOfTheWebViewsOwnScene() throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let sut = makeSUT()
        window.addSubview(sut.view)

        let sceneCoordinator = MockAppCoordinator()
        sceneCoordinator.window = window
        let otherWindowCoordinator = MockAppCoordinator()
        otherWindowCoordinator.window = UIWindow()
        Current.sceneManager.registerAppCoordinator(sceneCoordinator)
        // Registered last, so this is the app-wide coordinator every request used to land on.
        Current.sceneManager.registerAppCoordinator(otherWindowCoordinator)
        let settingsShown = expectation(description: "showSettings called")
        sceneCoordinator.onShowSettings = { settingsShown.fulfill() }

        sut.showSettingsViewController()

        wait(for: [settingsShown], timeout: 5)
        XCTAssertFalse(otherWindowCoordinator.showSettingsCalled)
    }

    /// Multi-window: the status bar's server menu switches the window it belongs to, not the one that
    /// registered last.
    func testOpeningAServerFromTheStatusBarGoesToTheCoordinatorOfTheWebViewsOwnScene() throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let sut = makeSUT()
        window.addSubview(sut.view)
        let other = Server.fake()

        let sceneCoordinator = MockAppCoordinator()
        sceneCoordinator.window = window
        let otherWindowCoordinator = MockAppCoordinator()
        otherWindowCoordinator.window = UIWindow()
        Current.sceneManager.registerAppCoordinator(sceneCoordinator)
        Current.sceneManager.registerAppCoordinator(otherWindowCoordinator)
        let serverOpened = expectation(description: "open(server:) called")
        sceneCoordinator.onOpenServer = { serverOpened.fulfill() }

        sut.openServer(other)

        wait(for: [serverOpened], timeout: 5)
        XCTAssertEqual(sceneCoordinator.openedServers.map(\.identifier), [other.identifier])
        XCTAssertTrue(otherWindowCoordinator.openedServers.isEmpty)
    }

    /// Without a window to resolve a scene from, the app-wide coordinator is still the right answer.
    func testShowSettingsFallsBackToTheAppWideCoordinatorWithoutAWindow() {
        let sut = makeSUT()
        let coordinator = MockAppCoordinator()
        Current.sceneManager.registerAppCoordinator(coordinator)
        let settingsShown = expectation(description: "showSettings called")
        coordinator.onShowSettings = { settingsShown.fulfill() }

        sut.showSettingsViewController()

        wait(for: [settingsShown], timeout: 5)
    }

    private func makeSUT(server: Server = .fake()) -> WebViewController {
        let sut = WebViewController(server: server)
        sut.isSceneActive = { _ in true }
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
        sut.setValue(containerView, forKey: "view")
        return sut
    }

    private func waitUntil(
        _ condition: @escaping () -> Bool,
        timeout: TimeInterval = 30,
        file: StaticString = #file,
        line: UInt = #line
    ) async {
        let deadline = Date(timeIntervalSinceNow: timeout)
        while !condition(), Date() < deadline {
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        XCTAssertTrue(condition(), "condition not met within \(timeout)s", file: file, line: line)
    }
}

/// A main-frame navigation response with the given status, for the response-policy delegate.
private final class FakeNavigationResponse: WKNavigationResponse {
    private let fakeResponse: HTTPURLResponse

    init(statusCode: Int) throws {
        self.fakeResponse = try XCTUnwrap(HTTPURLResponse(
            url: XCTUnwrap(URL(string: "https://example.com/lovelace")),
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        ))
        super.init()
        // Kept alive for the rest of the run: WebKit's `dealloc` retains the API object that only its
        // own initialisers create, so releasing a plainly initialised instance crashes.
        _ = Unmanaged.passRetained(self)
    }

    override var isForMainFrame: Bool { true }
    override var response: URLResponse { fakeResponse }
}

private final class FakeChallengeSender: NSObject, URLAuthenticationChallengeSender {
    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
    func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
    func cancel(_ challenge: URLAuthenticationChallenge) {}
}

private final class FakeWebsiteDataStoreHandler: WebsiteDataStoreHandlerProtocol {
    private(set) var cleanCacheCallCount = 0
    private(set) var cleanFrontendAssetCacheIfNeededCallCount = 0
    private(set) var lastDataTypes: Set<String>?
    var completesFrontendAssetCacheCleanImmediately = true
    var frontendAssetCacheCleanResult = false
    private var pendingCompletion: (() -> Void)?
    private var pendingFrontendAssetCacheCompletion: ((Bool) -> Void)?

    func cleanCache(dataTypes: Set<String>, completion: (() -> Void)?) {
        cleanCacheCallCount += 1
        lastDataTypes = dataTypes
        pendingCompletion = completion
    }

    func cleanFrontendAssetCacheIfNeeded(completion: ((Bool) -> Void)?) {
        cleanFrontendAssetCacheIfNeededCallCount += 1
        pendingFrontendAssetCacheCompletion = completion
        if completesFrontendAssetCacheCleanImmediately {
            invokePendingFrontendAssetCacheCompletion(didClean: frontendAssetCacheCleanResult)
        }
    }

    func invokePendingCompletion() {
        let completion = pendingCompletion
        pendingCompletion = nil
        completion?()
    }

    func invokePendingFrontendAssetCacheCompletion(didClean: Bool) {
        let completion = pendingFrontendAssetCacheCompletion
        pendingFrontendAssetCacheCompletion = nil
        completion?(didClean)
    }
}

@MainActor
final class WebViewControllerURLLoadingTests: XCTestCase {
    private var previousRefreshNetworkInformation: (() async -> Void)!
    private var previousWebsiteDataStoreHandler: WebsiteDataStoreHandlerProtocol!
    private var websiteDataStoreHandler: FakeWebsiteDataStoreHandler!

    override func setUp() {
        super.setUp()
        previousRefreshNetworkInformation = Current.connectivity.refreshNetworkInformation
        previousWebsiteDataStoreHandler = Current.websiteDataStoreHandler
        websiteDataStoreHandler = FakeWebsiteDataStoreHandler()
        Current.connectivity.refreshNetworkInformation = {}
        Current.websiteDataStoreHandler = websiteDataStoreHandler
    }

    override func tearDown() {
        Current.connectivity.refreshNetworkInformation = previousRefreshNetworkInformation
        Current.websiteDataStoreHandler = previousWebsiteDataStoreHandler
        websiteDataStoreHandler = nil
        super.tearDown()
    }

    func testLoadActiveURLSkipsWhileRecentAttemptIsInFlight() {
        let sut = makeSUT()
        let inFlight = neverFinishingTask()
        sut.loadActiveURLTask = inFlight
        sut.loadActiveURLTaskStartDate = Current.date()

        sut.loadActiveURLIfNeeded()

        XCTAssertEqual(sut.loadActiveURLTask, inFlight)
        XCTAssertFalse(inFlight.isCancelled)
        inFlight.cancel()
    }

    func testLoadActiveURLCancelsAndReplacesStaleAttempt() async {
        let sut = makeSUT()
        let stale = neverFinishingTask()
        sut.loadActiveURLTask = stale
        sut.loadActiveURLTaskStartDate = Current.date()
            .addingTimeInterval(-WebViewController.loadActiveURLStaleInterval)

        sut.loadActiveURLIfNeeded()

        XCTAssertTrue(stale.isCancelled)
        XCTAssertNotNil(sut.loadActiveURLTask)
        XCTAssertNotEqual(sut.loadActiveURLTask, stale)

        await sut.loadActiveURLTask?.value
        XCTAssertNil(sut.loadActiveURLTask)
    }

    /// Assist opened on a cold launch covers the frontend before it first appears, so the events that
    /// normally load the page pass while it is hidden. Closing Assist must start the load and tell the host.
    func testOverlayDismissalLoadsTheActiveURLAndTellsTheHost() async {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        var uncovered = 0
        let subscription = overlayState.frontendUncovered.sink { uncovered += 1 }
        defer { subscription.cancel() }

        sut.handleOverlayDismissed()

        XCTAssertEqual(websiteDataStoreHandler.cleanFrontendAssetCacheIfNeededCallCount, 1)
        XCTAssertNotNil(sut.loadActiveURLTask)
        XCTAssertEqual(uncovered, 1)
        await sut.loadActiveURLTask?.value
    }

    func testLoadActiveURLDoesNothingWhileAppIsInBackground() {
        let sut = makeSUT()
        sut.isAppInBackground = { true }

        sut.loadActiveURLIfNeeded()

        XCTAssertEqual(websiteDataStoreHandler.cleanFrontendAssetCacheIfNeededCallCount, 0)
        XCTAssertNil(sut.loadActiveURLTask)
        XCTAssertNil(sut.loadActiveURLTaskStartDate)
    }

    /// The blank page behind the logged-out empty state reads as the wrong URL, so without this the
    /// next trigger — a settings sheet closing, the app coming back to the foreground, the token
    /// update the log out itself writes — would navigate back into the server the user just left.
    func testLoadActiveURLDoesNothingAfterLogOut() {
        let sut = makeSUT()
        sut.didLogOut = true

        sut.loadActiveURLIfNeeded()

        XCTAssertEqual(websiteDataStoreHandler.cleanFrontendAssetCacheIfNeededCallCount, 0)
        XCTAssertNil(sut.loadActiveURLTask)
        XCTAssertNil(sut.loadActiveURLTaskStartDate)
    }

    func testLoadActiveURLDoesNothingBeforeTheWebViewIsBuilt() {
        let sut = makeSUT()
        sut.webView = nil

        sut.loadActiveURLIfNeeded()

        XCTAssertEqual(websiteDataStoreHandler.cleanFrontendAssetCacheIfNeededCallCount, 0)
        XCTAssertNil(sut.loadActiveURLTask)
        XCTAssertNil(sut.loadActiveURLTaskStartDate)
    }

    /// The cache-clean check is asynchronous, so a log out can land between the two halves of an
    /// attempt that already passed the guard on the way in.
    func testLoadActiveURLDoesNothingWhenLogOutLandsDuringCacheCleanCheck() {
        let sut = makeSUT()
        websiteDataStoreHandler.completesFrontendAssetCacheCleanImmediately = false
        sut.loadActiveURLIfNeeded()

        sut.didLogOut = true
        websiteDataStoreHandler.invokePendingFrontendAssetCacheCompletion(didClean: true)

        XCTAssertNil(sut.loadActiveURLTask)
        XCTAssertNil(sut.loadActiveURLTaskStartDate)
    }

    func testShowLoggedOutStateCancelsInFlightActiveURLAttempt() {
        let sut = makeSUT()
        let inFlight = neverFinishingTask()
        sut.loadActiveURLTask = inFlight
        sut.loadActiveURLTaskStartDate = Current.date()

        sut.showLoggedOutState()

        XCTAssertTrue(inFlight.isCancelled)
        XCTAssertNil(sut.loadActiveURLTask)
        XCTAssertNil(sut.loadActiveURLTaskStartDate)
    }

    func testLoadActiveURLResumesOnceLoggedBackIn() {
        let sut = makeSUT()
        sut.didLogOut = true
        sut.loadActiveURLIfNeeded()

        sut.didLogOut = false
        sut.loadActiveURLIfNeeded()

        XCTAssertEqual(websiteDataStoreHandler.cleanFrontendAssetCacheIfNeededCallCount, 1)
        XCTAssertNotNil(sut.loadActiveURLTask)
        sut.loadActiveURLTask?.cancel()
    }

    func testLoadActiveURLWaitsForFrontendAssetCacheCleanCheckBeforeLoading() async {
        let sut = makeSUT()
        websiteDataStoreHandler.completesFrontendAssetCacheCleanImmediately = false

        sut.loadActiveURLIfNeeded()

        XCTAssertEqual(websiteDataStoreHandler.cleanFrontendAssetCacheIfNeededCallCount, 1)
        XCTAssertNil(sut.loadActiveURLTask)

        websiteDataStoreHandler.invokePendingFrontendAssetCacheCompletion(didClean: true)

        XCTAssertNotNil(sut.loadActiveURLTask)
        await sut.loadActiveURLTask?.value
    }

    func testLoadActiveURLRechecksBackgroundStateAfterFrontendAssetCacheCleanCheck() {
        var isAppInBackground = false
        let sut = makeSUT()
        sut.isAppInBackground = { isAppInBackground }
        websiteDataStoreHandler.completesFrontendAssetCacheCleanImmediately = false

        sut.loadActiveURLIfNeeded()
        isAppInBackground = true
        websiteDataStoreHandler.invokePendingFrontendAssetCacheCompletion(didClean: false)

        XCTAssertNil(sut.loadActiveURLTask)
        XCTAssertNil(sut.loadActiveURLTaskStartDate)
    }

    /// A page that failed to load while the scene was away is not coming back on its own, and nothing is
    /// behind the deferred empty state to look at, so activation reloads it: the loader goes up, and a
    /// failure that persists shows the empty state right away this time.
    func testBecomingActiveReloadsAFrontendWhosePageFailedWhileTheSceneWasNotActive() async {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.isSceneActive = { _ in false }
        sut.connectionState = .disconnected
        sut.latestLoadError = URLError(.notConnectedToInternet)
        sut.showEmptyState()
        XCTAssertTrue(sut.isEmptyStateDeferredUntilActive)

        sut.isSceneActive = { _ in true }
        sut.handleSceneDidActivate()

        XCTAssertFalse(sut.isEmptyStateDeferredUntilActive)
        XCTAssertNil(overlayState.emptyState)
        // Server.fake()'s active URL; set when the provisional navigation starts.
        await waitUntil { sut.webView.url != nil }
        XCTAssertEqual(sut.webView.url?.host, "homeassistant.local")
        // The hard reload armed the grace period the way any reload does.
        XCTAssertNotNil(sut.emptyStateTimer)
    }

    func testLoadActiveURLRequestsNavigationAndClearsInFlightState() async {
        let sut = makeSUT()

        sut.loadActiveURLIfNeeded()
        XCTAssertNotNil(sut.loadActiveURLTask)
        await sut.loadActiveURLTask?.value

        XCTAssertNil(sut.loadActiveURLTask)
        XCTAssertNil(sut.loadActiveURLTaskStartDate)
        // Server.fake()'s active URL; set when the provisional navigation starts.
        await waitUntil { sut.webView.url != nil }
        XCTAssertEqual(sut.webView.url?.host, "homeassistant.local")
    }

    func testLoadActiveURLShowsNoActiveURLOverlayWhenNoURLIsAvailable() async {
        let sut = makeSUT(server: .fake(update: { info in
            info.connection.set(address: nil, for: .external)
            // Re-evaluate now so the load attempt doesn't change the stored active URL type,
            // which would fire the server observer and enqueue a stray load into later tests.
            _ = info.connection.evaluateActiveURL()
        }))
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState

        sut.loadActiveURLIfNeeded()
        await sut.loadActiveURLTask?.value

        XCTAssertTrue(overlayState.showsNoActiveURL)
        XCTAssertNil(sut.loadActiveURLTask)
    }

    /// When an attempt hung and the web view is still blank, the last-known URL must load
    /// synchronously -- without waiting for any async work, which just hung once already.
    func testStaleAttemptTriggersImmediateFallbackLoadFromLastKnownState() async {
        let gate = AsyncGate()
        Current.connectivity.refreshNetworkInformation = { await gate.holdIfNeeded() }
        let sut = makeSUT()

        gate.shouldHold = true
        loadActiveURLHoldingAtGate(sut)
        let hungAttempt = sut.loadActiveURLTask
        await waitUntil { gate.waiterCount == 1 }
        sut.loadActiveURLTaskStartDate = Current.date()
            .addingTimeInterval(-WebViewController.loadActiveURLStaleInterval)

        loadActiveURLHoldingAtGate(sut)

        // The replacement attempt is itself parked at the gate, so only the synchronous
        // fallback can have loaded anything.
        await waitUntil { sut.webView.url != nil }
        XCTAssertEqual(sut.webView.url?.host, "homeassistant.local")

        await waitUntil { gate.waiterCount == 2 }
        gate.releaseAll()
        await hungAttempt?.value
        await sut.loadActiveURLTask?.value
        XCTAssertNil(sut.loadActiveURLTask)
    }

    /// Regression test for the stuck blank web view: an attempt that hung, was declared stale, and
    /// was replaced must not clear (or otherwise affect) the attempt that replaced it when it
    /// eventually resumes.
    func testCancelledStaleAttemptDoesNotClearItsReplacement() async {
        let gate = AsyncGate()
        Current.connectivity.refreshNetworkInformation = { await gate.holdIfNeeded() }
        let sut = makeSUT()

        // First attempt hangs refreshing network information.
        gate.shouldHold = true
        loadActiveURLHoldingAtGate(sut)
        let hungAttempt = sut.loadActiveURLTask
        XCTAssertNotNil(hungAttempt)
        await waitUntil { gate.waiterCount == 1 }
        guard gate.waiterCount == 1 else {
            gate.releaseAll()
            return
        }

        // Once stale, a new call cancels it and the replacement completes normally.
        sut.loadActiveURLTaskStartDate = Current.date()
            .addingTimeInterval(-WebViewController.loadActiveURLStaleInterval)
        gate.shouldHold = false
        loadActiveURLHoldingAtGate(sut)
        XCTAssertEqual(hungAttempt?.isCancelled, true)
        await sut.loadActiveURLTask?.value
        XCTAssertNil(sut.loadActiveURLTask)

        // A third attempt is in flight when the hung attempt finally wakes up.
        gate.shouldHold = true
        loadActiveURLHoldingAtGate(sut)
        let inFlightAttempt = sut.loadActiveURLTask
        XCTAssertNotNil(inFlightAttempt)
        await waitUntil { gate.waiterCount == 2 }
        guard gate.waiterCount == 2 else {
            gate.releaseAll()
            return
        }

        gate.releaseNext() // resumes only the hung (cancelled) attempt
        await hungAttempt?.value

        XCTAssertEqual(sut.loadActiveURLTask, inFlightAttempt)

        gate.releaseNext()
        await inFlightAttempt?.value
        XCTAssertNil(sut.loadActiveURLTask)
    }

    /// Starts an attempt whose network refresh `AsyncGate` may hold. Nothing else is held: whatever
    /// else refreshes network information while the test runs passes straight through.
    private func loadActiveURLHoldingAtGate(_ sut: WebViewController) {
        AsyncGate.$holdsCallers.withValue(true) {
            sut.loadActiveURLIfNeeded()
        }
    }

    /// A server on a closed loopback port, so nothing the tests load reaches a real instance.
    private var loopbackServer: Server {
        .fake { info in
            info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
            _ = info.connection.evaluateActiveURL()
        }
    }

    func testLocalDashboardCapturesOnlyAnUnobstructedPanelAndReusesIt() async throws {
        let html = """
        <!doctype html><head><title>Panel</title></head>
        <home-assistant><ha-panel-lovelace></ha-panel-lovelace></home-assistant>
        <!-- /frontend_latest/ -->
        <script>
        const app = document.querySelector("home-assistant");
        const dialog = document.body.appendChild(document.createElement("dialog"));
        dialog.showModal();
        Object.defineProperty(app, "hass", {
          get() {
            if (dialog.open) document.title = "Probed behind dialog";
            return {connection: {connected: true}};
          }
        });
        const panel = document.querySelector("ha-panel-lovelace");
        panel.urlPath = "lovelace";
        panel.lovelace = {rawConfig: {views: [{title: "Kitchen"}]}};
        panel.attachShadow({mode: "open"}).innerHTML = '<hui-root style="display:block">Kitchen</hui-root>';
        </script>
        """
        let peer = try CannedHTTPResponseServer(response: CannedHTTPResponseServer.httpResponse(
            status: "200 OK\r\nContent-Type: text/html", body: html
        ))
        defer { peer.stop() }
        let listeningPort = await peer.waitForPort()
        let port = try XCTUnwrap(listeningPort)
        let base = try XCTUnwrap(URL(string: "http://127.0.0.1:\(port)"))
        let previousNetwork = Current.connectivity.lastKnownNetworkState
        Current.connectivity.lastKnownNetworkState = { NetworkState(ssid: "unit_tests") }
        defer {
            Current.connectivity.lastKnownNetworkState = previousNetwork
        }
        let server = Server.fake { info in
            info.connection.internalSSIDs = ["unit_tests"]
            info.connection.set(address: base, for: .internal)
            info.connection.set(address: base, for: .external)
            _ = info.connection.evaluateActiveURL()
        }
        let sut = makeSUT(server: server)
        let previous = Current.settingsStore.prefs.object(forKey: "localDashboardEnabled")
        Current.settingsStore.localDashboardEnabled = true
        defer {
            sut.discardLocalDashboard()
            LocalDashboardCache.remove(serverID: server.identifier.rawValue)
            Current.settingsStore.prefs.set(previous, forKey: "localDashboardEnabled")
        }
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let host = UIViewController()
        window.rootViewController = host
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        let web = try XCTUnwrap(sut.webView)
        host.view.addSubview(web)
        sut.prefetchDashboardPreview()
        let cache = try XCTUnwrap(sut.dashboardPrefetch?.cache)
        XCTAssertFalse(cache.hasPage)
        await sut.startDashboard(URLRequest(url: cache.url))
        await waitUntil { web.title == "Panel" && !web.isLoading }
        XCTAssertNil(cache.preview())
        sut.connectionState = .loaded
        sut.dashboardDidConnect()
        // Wait for the first capture attempt, not just for the much earlier HTML download.
        await waitUntil { web.title == "Probed behind dialog" }
        XCTAssertFalse(cache.hasPage)
        XCTAssertNil(cache.preview())
        _ = try await web.evaluateJavaScript("document.querySelector('dialog').close(); true")
        await waitUntil { cache.preview() != nil }
        let bytes = try XCTUnwrap(cache.preview()?.0)
        XCTAssertNotNil(UIImage(data: bytes))
        XCTAssertNil(cache.page())
        sut.dashboardCapture?.cancel()
        let current = try XCTUnwrap(web.url)
        _ = try await web.evaluateJavaScript("""
        panel.remove();
        const home = app.appendChild(document.createElement("ha-panel-home"));
        home.style.display = "block";
        home.attachShadow({mode:"open"}).innerHTML = "<div>Home</div>";
        true
        """)
        let homeSaved = await sut.captureDashboard(cache, current: current)
        XCTAssertTrue(homeSaved)
        let homePreview = cache.preview()?.0
        _ = try await web.evaluateJavaScript("""
        const query = document.querySelector.bind(document);
        let probes = 0;
        document.querySelector = selector => {
          if (selector === "home-assistant" && ++probes === 2) dialog.showModal();
          return query(selector);
        };
        true
        """)
        let covered = await sut.captureDashboard(cache, current: current)
        XCTAssertFalse(covered)
        XCTAssertEqual(cache.preview()?.0, homePreview)
        sut.discardLocalDashboard()
        sut.prefetchDashboardPreview()
        let decoded = await sut.dashboardPrefetch?.task.value
        XCTAssertNotNil(decoded)
        XCTAssertEqual(sut.dashboardPrefetch?.cache, cache)
    }

    func testEnablingAfterLoadStartsCaptureAndClearsOnlyMatchingWindows() throws {
        let url = try XCTUnwrap(URL(string: "https://dashboard.invalid/home"))
        let server = Server.fake { info in
            info.connection.set(address: URL(string: "https://dashboard.invalid"), for: .external)
            _ = info.connection.evaluateActiveURL()
        }
        let sut = makeSUT(server: server)
        let web = LoadRecordingWebView()
        web.currentURL = url
        sut.webView = web
        sut.observeConnectionNotifications()
        let previous = Current.settingsStore.prefs.object(forKey: "localDashboardEnabled")
        defer {
            sut.discardLocalDashboard()
            Current.settingsStore.prefs.set(previous, forKey: "localDashboardEnabled")
        }
        sut.connectionState = .loaded
        Current.settingsStore.localDashboardEnabled = true
        let first = try XCTUnwrap(sut.dashboardCache)
        XCTAssertNotNil(sut.dashboardCapture)
        XCTAssertEqual(sut.dashboardCaptureURL, url)
        try sut.trackDashboardRoute(XCTUnwrap(URL(string: "https://dashboard.invalid/lovelace")))
        XCTAssertTrue(sut.dashboardCapture?.isCancelled == true)
        XCTAssertEqual(sut.dashboardCaptureURL, url)
        LocalDashboardCache.remove(serverID: UUID().uuidString)
        XCTAssertEqual(sut.dashboardCache, first)
        LocalDashboardCache.remove(serverID: server.identifier.rawValue)
        XCTAssertNil(sut.dashboardCache)
        sut.dashboardDidConnect()
        XCTAssertNotEqual(try XCTUnwrap(sut.dashboardCache), first)
    }

    func testPublicPageFetchUsesHTTPSWithoutCookies() async throws {
        let sut = makeSUT()
        let url = try XCTUnwrap(URL(string: "https://dashboard.invalid/lovelace"))
        let cache = try XCTUnwrap(sut.dashboardStore(for: url))
        let previous = Current.settingsStore.prefs.object(forKey: "localDashboardEnabled")
        let handler = ConnectivityURLProtocol.handler
        Current.settingsStore.localDashboardEnabled = true
        sut.dashboardCache = cache
        defer {
            ConnectivityURLProtocol.handler = handler
            sut.discardLocalDashboard()
            cache.remove()
            Current.settingsStore.prefs.set(previous, forKey: "localDashboardEnabled")
        }
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [ConnectivityURLProtocol.self]
        let reply = try XCTUnwrap(HTTPURLResponse(
            url: url, statusCode: 200, httpVersion: nil, headerFields: ["Content-Type": "text/html"]
        ))
        let data = Data("<home-assistant></home-assistant><!-- /frontend_latest/ -->".utf8)
        ConnectivityURLProtocol.handler = { task, client in
            XCTAssertEqual(task.request.url, url)
            XCTAssertNil(task.request.value(forHTTPHeaderField: "Cookie"))
            XCTAssertNil(task.request.value(forHTTPHeaderField: "Authorization"))
            client.urlProtocol(task, didReceive: reply, cacheStoragePolicy: .notAllowed)
            client.urlProtocol(task, didLoad: data)
            client.urlProtocolDidFinishLoading(task)
        }
        await sut.fillDashboardPage(cache, config: config)
        XCTAssertEqual(cache.page()?.0, data)
    }

    func testAuthenticationFailureBypassesCacheWithoutDroppingRetry() async throws {
        let sut = makeSUT()
        let web = LoadRecordingWebView()
        sut.webView = web
        sut.connectionState = .authInvalid
        let previous = Current.settingsStore.prefs.object(forKey: "localDashboardEnabled")
        Current.settingsStore.localDashboardEnabled = true
        defer { Current.settingsStore.prefs.set(previous, forKey: "localDashboardEnabled") }
        let url = try XCTUnwrap(URL(string: "https://other.invalid/?external_auth=1"))
        await sut.startDashboard(URLRequest(url: url))
        XCTAssertEqual(web.loadedRequests.first?.url, url)
        XCTAssertNil(sut.dashboardCache)
    }

    func testStalledCachedDocumentFallsBackToTheActiveURL() async throws {
        let server = Server.fake { info in
            info.connection.set(address: URL(string: "https://dashboard.invalid"), for: .external)
            _ = info.connection.evaluateActiveURL()
        }
        let sut = makeSUT(server: server)
        let web = LoadRecordingWebView()
        sut.webView = web
        let previous = Current.settingsStore.prefs.object(forKey: "localDashboardEnabled")
        Current.settingsStore.localDashboardEnabled = true
        defer {
            sut.discardLocalDashboard()
            LocalDashboardCache.remove(serverID: sut.server.identifier.rawValue)
            Current.settingsStore.prefs.set(previous, forKey: "localDashboardEnabled")
        }
        sut.prefetchDashboardPreview()
        let cache = try XCTUnwrap(sut.dashboardPrefetch?.cache)
        let response = try XCTUnwrap(HTTPURLResponse(
            url: cache.url, statusCode: 200, httpVersion: nil, headerFields: ["Content-Type": "text/html"]
        ))
        let html = "<home-assistant></home-assistant><!-- /frontend_latest/ -->"
        try cache.savePage(Data(html.utf8), response: response)
        web.currentURL = cache.url
        await sut.startDashboard(URLRequest(url: cache.url))
        XCTAssertTrue(web.loadedRequests.isEmpty)
        XCTAssertNotNil(sut.dashboardNavigation)
        sut.connectionState = .connected
        sut.dashboardDidConnect()
        XCTAssertNil(sut.dashboardFallback)
        XCTAssertTrue(cache.hasPage)
        await sut.startDashboard(URLRequest(url: cache.url))
        try sut.trackDashboardRoute(XCTUnwrap(URL(string: "https://dashboard.invalid/energy")))
        XCTAssertNil(sut.dashboardFallback)
        XCTAssertTrue(cache.hasPage)
        sut.connectionState = .loaded
        await sut.startDashboard(URLRequest(url: cache.url))
        await sut.dashboardFallback?.value
        XCTAssertFalse(cache.hasPage)
        XCTAssertEqual(web.loadedRequests.map(\.url), [cache.url])
    }

    func testTheLastPageIsRestoredOnTheActiveAddress() async throws {
        let previousRestore = Current.settingsStore.restoreLastURL
        Current.settingsStore.restoreLastURL = true
        defer { Current.settingsStore.restoreLastURL = previousRestore }
        let sut = makeSUT(server: loopbackServer)
        let webView = LoadRecordingWebView()
        sut.webView = webView
        sut.initialURLPath = "/lovelace/garden?edit=1"

        sut.loadActiveURLIfNeeded()
        await waitUntil { !webView.loadedRequests.isEmpty }

        let loaded = try XCTUnwrap(webView.loadedRequests.first?.url)
        XCTAssertEqual(loaded.host, "127.0.0.1")
        XCTAssertEqual(loaded.path, "/lovelace/garden")
        XCTAssertEqual(loaded.query, "edit=1")
        XCTAssertEqual(sut.initialURL, loaded)
    }

    /// Moving between internal and external addresses keeps the page the user was on.
    func testTheCurrentPageIsKeptWhenTheAddressChanges() async throws {
        let sut = makeSUT(server: loopbackServer)
        let webView = LoadRecordingWebView()
        webView.currentURL = URL(string: "http://127.0.0.2:9/lovelace/energy?external_auth=1&tab=2#graph")
        sut.webView = webView

        sut.loadActiveURLIfNeeded()
        await waitUntil { !webView.loadedRequests.isEmpty }

        let loaded = try XCTUnwrap(webView.loadedRequests.first?.url)
        let components = try XCTUnwrap(URLComponents(url: loaded, resolvingAgainstBaseURL: false))
        XCTAssertEqual(components.host, "127.0.0.1")
        XCTAssertEqual(components.path, "/lovelace/energy")
        XCTAssertEqual(components.queryItems?.map(\.name), ["external_auth", "tab"])
        XCTAssertEqual(components.fragment, "graph")
    }

    func testKioskModeLoadsTheConfiguredDashboard() async throws {
        try await withKiosk(dashboard: "lovelace/wall") {
            let sut = makeSUT(server: loopbackServer)
            let webView = LoadRecordingWebView()
            sut.webView = webView

            sut.loadActiveURLIfNeeded()
            await waitUntil { !webView.loadedRequests.isEmpty }

            XCTAssertEqual(webView.loadedRequests.first?.url?.path, "/lovelace/wall")
        }
    }

    func testPickingAKioskDashboardNavigatesTheWebView() async throws {
        try await withKiosk(dashboard: "/lovelace/hall") {
            let sut = makeSUT(server: loopbackServer)
            let webView = LoadRecordingWebView()
            sut.webView = webView

            sut.applyKioskDashboard()

            await waitUntil { !webView.loadedRequests.isEmpty }
            XCTAssertEqual(webView.loadedRequests.first?.url?.path, "/lovelace/hall")
        }
    }

    private func withKiosk(dashboard: String, _ body: () async throws -> Void) async throws {
        let previousDatabase = Current.database
        let previousKiosk = Current.kiosk
        let previousSensors = Current.sensors
        defer {
            Current.database = previousDatabase
            Current.kiosk = previousKiosk
            Current.sensors = previousSensors
        }
        // Turning kiosk mode on turns its sensors on, which must not reach the app's own container.
        Current.sensors = SensorContainer()
        let database = try DatabaseQueue()
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }
        Current.database = { database }
        var settings = KioskSettings()
        settings.enabled = true
        settings.dashboard = dashboard
        try await database.write { db in
            try settings.insert(db, onConflict: .replace)
        }
        Current.kiosk = KioskModeManager()
        try await body()
    }

    private func makeSUT(server: Server = .fake()) -> WebViewController {
        let sut = WebViewController(server: server)
        sut.isSceneActive = { _ in true }
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
        // KVC-setting the view bypasses loadView/viewDidLoad, so the webView the URL-loading
        // paths dereference must be provided explicitly.
        sut.setValue(containerView, forKey: "view")
        sut.webView = WKWebView(frame: containerView.bounds)
        sut.isAppInBackground = { false }
        return sut
    }

    private func neverFinishingTask() -> Task<Void, Never> {
        Task { try? await Task.sleep(nanoseconds: 60 * 1_000_000_000) }
    }

    private func waitUntil(
        _ condition: @escaping () -> Bool,
        timeout: TimeInterval = 30,
        file: StaticString = #file,
        line: UInt = #line
    ) async {
        let deadline = Date(timeIntervalSinceNow: timeout)
        while !condition(), Date() < deadline {
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        XCTAssertTrue(condition(), "condition not met within \(timeout)s", file: file, line: line)
    }
}

/// Parks `refreshNetworkInformation` calls while `shouldHold` is set, releasing them one at a
/// time in arrival order so tests can interleave hung and healthy load attempts deterministically.
private final class AsyncGate: @unchecked Sendable {
    /// Set around the calls that start the attempts a test means to hold. The closure the gate stands
    /// in for is global, so a webhook send or a network path update while the test runs calls it too,
    /// and holding those as well throws off the counts and the release order the tests rely on.
    @TaskLocal static var holdsCallers = false

    private let lock = NSLock()
    private var waiters = [CheckedContinuation<Void, Never>]()
    private var holding = false

    var shouldHold: Bool {
        get {
            lock.lock()
            defer { lock.unlock() }
            return holding
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            holding = newValue
        }
    }

    var waiterCount: Int {
        lock.lock()
        defer { lock.unlock() }
        return waiters.count
    }

    func holdIfNeeded() async {
        guard shouldHold, Self.holdsCallers else { return }
        await withCheckedContinuation { continuation in
            lock.lock()
            guard holding else {
                lock.unlock()
                continuation.resume()
                return
            }
            waiters.append(continuation)
            lock.unlock()
        }
    }

    func releaseNext() {
        lock.lock()
        let waiter = waiters.isEmpty ? nil : waiters.removeFirst()
        lock.unlock()
        waiter?.resume()
    }

    func releaseAll() {
        lock.lock()
        holding = false
        let released = waiters
        waiters.removeAll()
        lock.unlock()
        released.forEach { $0.resume() }
    }
}

private extension UIView {
    var containsFirstResponder: Bool {
        isFirstResponder || subviews.contains(where: \.containsFirstResponder)
    }
}
