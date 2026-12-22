import Combine
@testable import HomeAssistant
@testable import Shared
import SnapshotTesting
import SwiftUI
import UIKit
import WebKit
import XCTest

@MainActor
final class HomeAssistantViewTests: XCTestCase {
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

    func testDashboardStandBySnapshots() throws {
        let size = CGSize(width: 320, height: 568)
        let bounds = CGRect(origin: .zero, size: size)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        for style in [UIUserInterfaceStyle.light, .dark] {
            for saved in [true, false] {
                let state = WebFrontendOverlayState()
                let model = HomeAssistantViewModel(server: Server.fake(), overlayState: state)
                let controller = WebViewController(server: model.server)
                controller.overlayState = state
                let parent = UIViewController()
                let window = UIWindow(windowScene: scene)
                window.frame = bounds
                window.overrideUserInterfaceStyle = style
                window.rootViewController = parent
                window.isHidden = false
                defer {
                    controller.discardLocalDashboard()
                    window.isHidden = true
                    window.rootViewController = nil
                }
                parent.view.backgroundColor = .systemBackground
                if saved {
                    let web = WKWebView(frame: bounds.insetBy(dx: 8, dy: 28))
                    controller.webView = web
                    parent.view.addSubview(web)
                    let image = UIGraphicsImageRenderer(bounds: web.bounds, format: format).image { context in
                        // System teal differs between OS releases. Keep the alignment marker fixed.
                        UIColor(displayP3Red: 88 / 255, green: 192 / 255, blue: 205 / 255, alpha: 1).setFill()
                        context.fill(web.bounds)
                        (style == .light ? UIColor.white : UIColor.black).setFill()
                        context.fill(web.bounds.insetBy(dx: 6, dy: 6))
                    }
                    controller.showDashboardPreview(
                        image,
                        date: Date(timeIntervalSince1970: 1_704_110_400),
                        state: state
                    )
                }
                let content = ZStack {
                    if saved {
                        DashboardStandByOverlay(viewModel: model)
                    } else {
                        DashboardStandByOverlay.placeholder
                    }
                }
                .environment(\.locale, Locale(identifier: "en_US"))
                .environment(\.timeZone, .gmt)
                .environment(\.dynamicTypeSize, .large)
                let host = UIHostingController(rootView: content)
                parent.addChild(host)
                // Keep the content area constant across devices with different status bars.
                host.safeAreaRegions = []
                host.view.frame = bounds.insetBy(dx: 0, dy: 30)
                host.view.backgroundColor = .clear
                parent.view.addSubview(host.view)
                host.didMove(toParent: parent)
                window.layoutIfNeeded()
                let image = UIGraphicsImageRenderer(bounds: bounds, format: format).image { _ in
                    window.drawHierarchy(in: bounds, afterScreenUpdates: true)
                }
                // Keep the 3x and 2x renderings of the material and thin border separate.
                let savedName = window.screen.scale > 2 ? "saved-phone" : "saved"
                let name = saved ? savedName : "placeholder"
                if saved {
                    XCTAssertEqual(controller.dashboardImageView?.frame, controller.webView.frame)
                }
                // Compare the composited border in sRGB. Core Image's perceptual comparison
                // can report differences here even when the displayed colors are identical.
                let strategy: Snapshotting<UIImage, UIImage> = saved ?
                    .image(precision: 0.995) : .image(precision: 0.98, perceptualPrecision: 0.96)
                assertSnapshot(
                    of: image, as: strategy,
                    named: "\(name)-\(style == .light ? "light" : "dark")"
                )
            }
        }
    }

    func testDashboardOverlayCoversLoadingAndPreviewButLeavesConnectionErrorsAccessible() {
        let previous = Current.settingsStore.prefs.object(forKey: "localDashboardEnabled")
        Current.settingsStore.localDashboardEnabled = true
        defer { Current.settingsStore.prefs.set(previous, forKey: "localDashboardEnabled") }
        let state = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(server: Server.fake(), overlayState: state)
        let size = CGSize(width: 390, height: 844)
        func overlaySize() -> CGSize {
            let host = UIHostingController(rootView: DashboardStandByOverlay(viewModel: sut))
            return host.sizeThatFits(in: size)
        }

        XCTAssertEqual(overlaySize(), .zero)
        state.emptyState = emptyStateContent()
        XCTAssertEqual(overlaySize(), .zero)
        state.dashboardPreview = (UIImage(), Date())
        XCTAssertTrue(sut.showsDashboardPreview)
        XCTAssertEqual(overlaySize(), size)
        state.showsNoActiveURL = true
        XCTAssertFalse(sut.showsDashboardPreview)
        XCTAssertEqual(overlaySize(), .zero)
    }

    func testLoadedDashboardUncoversTheLivePageAndClearsThePreview() async {
        let state = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(server: server(version: .frontendLoadedExternalBus), overlayState: state)
        let controller = webViewController(overlayState: state, hasRenderedFrontend: true)
        controller.webView = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        sut.webViewController = controller
        sut.loaderMinimumDurationElapsed = true
        state.dashboardPreview = (UIImage(), Date())
        state.connectionState = .connected
        XCTAssertTrue(sut.showsDashboardPreview)
        XCTAssertEqual(sut.webViewContentOpacity, 1)
        state.connectionState = .loaded
        XCTAssertTrue(sut.isWebViewCoveredByStandBy)
        await waitUntil({ !sut.isFullScreenLoaderMounted }, timeout: 5)
        XCTAssertNil(state.dashboardPreview)
        XCTAssertFalse(sut.isWebViewCoveredByStandBy)
        XCTAssertFalse(sut.isFullScreenLoaderVisible)
        XCTAssertEqual(sut.contentOpacity, 1)
        sut.disappear(reduceMotion: true)
    }

    func testMakeWebViewControllerUsesProvidedServerAndHasNoInitialURLWithoutRestoration() {
        let server = Server.fake()
        let representable = FrontendView(
            server: server,
            onWebViewController: { _ in },
            overlayState: WebFrontendOverlayState()
        )

        let controller = representable.makeWebViewController()

        XCTAssertIdentical(controller.server, server)
        XCTAssertNil(controller.initialURL)
    }

    /// The stand-by server pill belongs to one window's frontend; without a window to resolve a scene from,
    /// the app-wide coordinator is still what presents the picker.
    func testPresentingServerSelectionFromTheStandByPillZoomsOutOfIt() {
        let sut = HomeAssistantViewModel(server: Server.fake())
        let coordinator = MockAppCoordinator()
        Current.sceneManager.registerAppCoordinator(coordinator)
        let pickerShown = expectation(description: "server picker shown")
        coordinator.onSelectServer = { pickerShown.fulfill() }

        sut.presentServerSelection()

        wait(for: [pickerShown], timeout: 1)
        XCTAssertTrue(coordinator.selectServerZoomedFromStandBy)
    }

    /// Picking a server in the stand-by view's empty state activates it through the coordinator; without a
    /// window to resolve a scene from, that is the app-wide one.
    func testActivatingAServerGoesThroughTheCoordinator() {
        let sut = HomeAssistantViewModel(server: Server.fake())
        let other = Server.fake()
        let coordinator = MockAppCoordinator()
        Current.sceneManager.registerAppCoordinator(coordinator)
        let activated = expectation(description: "server activated")
        coordinator.onActivateServer = { activated.fulfill() }

        sut.activate(server: other)

        wait(for: [activated], timeout: 1)
        XCTAssertEqual(coordinator.activatedServers.map(\.identifier), [other.identifier])
    }

    /// The tab bar's server menu resolves its coordinator from the frontend's window.
    func testSwitchingServerFromTheTabBarGoesThroughTheCoordinator() {
        let sut = HomeAssistantViewModel(server: Server.fake())
        let other = Server.fake()
        let coordinator = MockAppCoordinator()
        Current.sceneManager.registerAppCoordinator(coordinator)
        let opened = expectation(description: "server opened")
        coordinator.onOpenServer = { opened.fulfill() }

        sut.tabBar.open(server: other)

        wait(for: [opened], timeout: 1)
        XCTAssertEqual(coordinator.openedServers.map(\.identifier), [other.identifier])
    }

    /// Multi-window with the frontend detached (the tab bar's More list): switching from the tab bar still
    /// reaches this window's coordinator, not the one that registered last.
    func testWithTheFrontendDetachedTheTabBarSwitchesItsOwnWindow() {
        let windowCoordinator = MockAppCoordinator()
        let otherWindowCoordinator = MockAppCoordinator()
        let sut = HomeAssistantViewModel(server: Server.fake(), appCoordinator: windowCoordinator)
        let other = Server.fake()
        Current.sceneManager.registerAppCoordinator(windowCoordinator)
        Current.sceneManager.registerAppCoordinator(otherWindowCoordinator)
        let opened = expectation(description: "server opened")
        windowCoordinator.onOpenServer = { opened.fulfill() }

        sut.tabBar.open(server: other)

        wait(for: [opened], timeout: 1)
        XCTAssertNil(sut.webViewController)
        XCTAssertEqual(windowCoordinator.openedServers.map(\.identifier), [other.identifier])
        XCTAssertTrue(otherWindowCoordinator.openedServers.isEmpty)
    }

    /// Multi-window with the frontend detached: picking a server in the stand-by view still activates it in
    /// this window.
    func testWithTheFrontendDetachedActivatingAServerStaysInItsOwnWindow() {
        let windowCoordinator = MockAppCoordinator()
        let otherWindowCoordinator = MockAppCoordinator()
        let sut = HomeAssistantViewModel(server: Server.fake(), appCoordinator: windowCoordinator)
        let other = Server.fake()
        Current.sceneManager.registerAppCoordinator(windowCoordinator)
        Current.sceneManager.registerAppCoordinator(otherWindowCoordinator)
        let activated = expectation(description: "server activated")
        windowCoordinator.onActivateServer = { activated.fulfill() }

        sut.activate(server: other)

        wait(for: [activated], timeout: 1)
        XCTAssertNil(sut.webViewController)
        XCTAssertEqual(windowCoordinator.activatedServers.map(\.identifier), [other.identifier])
        XCTAssertTrue(otherWindowCoordinator.activatedServers.isEmpty)
    }

    func testEachFrontendViewWiresItsControllerToItsOwnOverlayState() {
        let overlayStateA = WebFrontendOverlayState()
        let overlayStateB = WebFrontendOverlayState()

        let controllerA = FrontendView(server: Server.fake(), overlayState: overlayStateA).makeWebViewController()
        let controllerB = FrontendView(server: Server.fake(), overlayState: overlayStateB).makeWebViewController()

        XCTAssertIdentical(controllerA.overlayState, overlayStateA)
        XCTAssertIdentical(controllerB.overlayState, overlayStateB)
        XCTAssertNotIdentical(controllerA.overlayState, controllerB.overlayState)
    }

    func testFrontendViewWiresResetActionToController() {
        var resetCalled = false
        let reconnectManager = WebViewReconnectManager()

        let controller = FrontendView(
            server: Server.fake(),
            resetFrontendAction: { resetCalled = true },
            reconnectManager: reconnectManager,
            overlayState: WebFrontendOverlayState()
        ).makeWebViewController()

        controller.resetFrontendAction?()

        XCTAssertTrue(resetCalled)
        XCTAssertIdentical(controller.reconnectManager, reconnectManager)
    }

    func testEnsureWebViewControllerBuildsTheFrontendOnceForTheTabBar() {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(server: Server.fake(), initialPath: "/energy", overlayState: overlayState)
        XCTAssertNil(sut.webViewController)

        sut.ensureWebViewController()
        let controller = sut.webViewController
        XCTAssertNotNil(controller)
        XCTAssertEqual(controller?.initialURLPath, "/energy")
        XCTAssertIdentical(controller?.overlayState, overlayState)

        sut.ensureWebViewController()
        XCTAssertIdentical(sut.webViewController, controller)

        sut.resetWebFrontend()
        XCTAssertNil(sut.webViewController)
    }

    func testHomeAssistantViewModelStartsWithStandbyLoaderUntilFrontendConnects() {
        let overlayState = WebFrontendOverlayState()
        overlayState.connectionState = .connected

        let sut = HomeAssistantViewModel(
            server: Server.fake(),
            overlayState: overlayState
        )

        XCTAssertTrue(sut.shouldShowStandByView)
        XCTAssertEqual(sut.standByOpacity, 1)
        XCTAssertEqual(overlayState.connectionState, .unknown)
        XCTAssertFalse(sut.loaderMinimumDurationElapsed)
    }

    /// The loader holds for its minimum duration whatever the frontend reports in the meantime, and comes
    /// down on its own once that has elapsed.
    func testTheLoaderComesDownOnItsOwnOnceItsMinimumDurationHasElapsed() async {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderMinimumDuration = .milliseconds(20)
        overlayState.isLoading = true
        overlayState.connectionState = .loaded
        XCTAssertFalse(sut.loaderMinimumDurationElapsed)
        XCTAssertTrue(sut.isFullScreenLoaderVisible)

        await waitUntil { sut.loaderMinimumDurationElapsed }

        XCTAssertFalse(sut.isFullScreenLoaderVisible)
        await waitUntil { !sut.isFullScreenLoaderMounted }
    }

    func testStandByViewIsVisibleWhileTheLoaderIsUp() {
        let sut = HomeAssistantViewModel(server: Server.fake())

        XCTAssertTrue(sut.isStandByViewVisible)
    }

    // MARK: - The App Labs native home: no web frontend at all

    /// The app's own pages have no frontend loading behind them, so there is no loader to show.
    func testStandByViewIsHiddenWhileTheNativeHomeIsOn() {
        let sut = HomeAssistantViewModel(server: Server.fake(), nativeHomeState: NativeHomeState(isEnabled: true))

        XCTAssertTrue(sut.isNativeHome)
        XCTAssertFalse(sut.isStandByViewVisible)
    }

    func testNoWebViewIsMadeWhileTheNativeHomeIsOn() {
        var webViewControllers = 0
        var nativeFrontends: [NativeHomeFrontend] = []
        let server = Server.fake()
        let sut = HomeAssistantViewModel(
            server: server,
            nativeHomeState: NativeHomeState(isEnabled: true),
            onWebViewController: { _ in webViewControllers += 1 },
            onNativeFrontend: { nativeFrontends.append($0) }
        )

        // Whoever asks, as the tab bar's slot does when it comes on screen.
        sut.ensureWebViewController()
        sut.resetWebFrontend()
        sut.ensureWebViewController()

        XCTAssertNil(sut.webViewController)
        XCTAssertEqual(webViewControllers, 0)
        XCTAssertEqual(nativeFrontends.count, 1)
        XCTAssertIdentical(nativeFrontends.first, sut.nativeFrontend)
        XCTAssertIdentical(nativeFrontends.first?.server, server)
    }

    func testSwitchingTheNativeHomeOnTakesTheWebViewDown() throws {
        var nativeFrontends = 0
        let sut = HomeAssistantViewModel(
            server: Server.fake(),
            nativeHomeState: NativeHomeState(isEnabled: false),
            onNativeFrontend: { _ in nativeFrontends += 1 }
        )
        sut.ensureWebViewController()
        let controller = try XCTUnwrap(sut.webViewController)
        XCTAssertNil(sut.nativeFrontend)

        sut.nativeHomeDidChange(isEnabled: true)

        XCTAssertTrue(controller.isRetired)
        XCTAssertNil(sut.webViewController)
        XCTAssertNotNil(sut.nativeFrontend)
        XCTAssertEqual(nativeFrontends, 1)
        XCTAssertFalse(sut.isStandByViewVisible)

        // And nothing brings one back for as long as it is on.
        sut.ensureWebViewController()
        XCTAssertNil(sut.webViewController)
    }

    func testSwitchingTheNativeHomeOffBringsTheWebFrontendBack() {
        let sut = HomeAssistantViewModel(server: Server.fake(), nativeHomeState: NativeHomeState(isEnabled: true))

        sut.nativeHomeDidChange(isEnabled: false)

        XCTAssertFalse(sut.isNativeHome)
        XCTAssertNil(sut.nativeFrontend)
        XCTAssertTrue(sut.isStandByViewVisible)
        sut.ensureWebViewController()
        XCTAssertNotNil(sut.webViewController)
        sut.webViewController?.retireFrontend()
    }

    /// The tabs and the bar's buttons have no frontend to send anything to: a tab is one of the
    /// app's own pages, and what has no native version yet is said.
    func testTheTabBarIsServedByTheAppsOwnPagesWhileTheNativeHomeIsOn() {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: Server.fake(),
            overlayState: overlayState,
            nativeHomeState: NativeHomeState(isEnabled: true)
        )
        let router = sut.tabBar.nativeHome.router

        sut.sidebar.onNavigate?("/energy")
        XCTAssertEqual(overlayState.currentPath, "/energy")

        sut.tabBar.onQuickSearch?()
        XCTAssertTrue(router.isShowingSearch)
        XCTAssertNil(router.unsupportedAction)

        sut.tabBar.onAssist?(nil)
        XCTAssertNotNil(router.assist)

        sut.sidebar.onShowNotifications?()
        XCTAssertTrue(router.isShowingNotifications)
        XCTAssertNil(sut.webViewController)
    }

    /// The no-active-URL block replaces the whole frontend, stand-by included, so nothing is layered over it.
    func testStandByViewIsHiddenWhileTheNoActiveURLStateShows() {
        let overlayState = WebFrontendOverlayState()
        overlayState.showsNoActiveURL = true

        let sut = HomeAssistantViewModel(server: Server.fake(), overlayState: overlayState)

        XCTAssertTrue(sut.shouldShowStandByView)
        XCTAssertFalse(sut.isStandByViewVisible)
    }

    func testConnectedHidesStandbyLoaderBeforeFrontendLoadedEventSupport() {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: Version(major: 2026, minor: 7, patch: 0)),
            overlayState: overlayState
        )
        sut.loaderMinimumDurationElapsed = true

        overlayState.connectionState = .connected

        XCTAssertFalse(sut.isFullScreenLoaderVisible)
    }

    func testConnectedDoesNotHideStandbyLoaderWhenFrontendLoadedEventIsSupported() {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderMinimumDurationElapsed = true

        overlayState.connectionState = .connected

        XCTAssertTrue(sut.isFullScreenLoaderVisible)
    }

    func testLoadedHidesStandbyLoaderWhenFrontendLoadedEventIsSupported() {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderMinimumDurationElapsed = true

        overlayState.connectionState = .loaded

        XCTAssertFalse(sut.isFullScreenLoaderVisible)
    }

    func testAppSideReloadRequiresFrontendLoadedAgainBeforeConnectedDismissesLoader() {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderMinimumDurationElapsed = true
        overlayState.connectionState = .loaded
        XCTAssertFalse(sut.isFullScreenLoaderVisible)

        // Pull-to-refresh / app-side refresh loads the document from scratch, so the fresh frontend
        // instance must fire `frontend/loaded` again before plain `connected` can dismiss the loader.
        overlayState.isLoading = true
        sut.loaderMinimumDurationElapsed = true
        overlayState.connectionState = .connected
        XCTAssertTrue(sut.isFullScreenLoaderVisible)

        overlayState.connectionState = .loaded
        XCTAssertFalse(sut.isFullScreenLoaderVisible)
    }

    func testConnectedDismissesLoaderAfterWebsocketBlipWithinSamePageLoad() {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )

        // `frontend/loaded` arrives while the loader minimum duration is still running, then the websocket
        // blips; the living page fires `loaded` only once, so the reconnect reports plain `connected`.
        overlayState.connectionState = .loaded
        overlayState.connectionState = .disconnected
        sut.loaderMinimumDurationElapsed = true
        overlayState.connectionState = .connected

        XCTAssertFalse(sut.isFullScreenLoaderVisible)
    }

    /// A page restored from WebKit's page cache never re-announces `frontend/loaded`, which leaves the loader
    /// with no signal at all, so once the navigation itself has finished it has to give up rather than cover a
    /// working frontend forever.
    func testWatchdogDismissesStandbyLoaderWhenTheFrontendNeverReportsAfterLoading() async {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderWatchdogTimeout = .milliseconds(20)

        overlayState.isLoading = true
        overlayState.isLoading = false

        await waitUntil { !sut.isFullScreenLoaderMounted }
        XCTAssertFalse(sut.isFullScreenLoaderVisible)
        XCTAssertFalse(sut.shouldShowStandByView)
    }

    func testWatchdogLeavesStandbyViewUpWhenAnEmptyStateIsShowing() async {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderWatchdogTimeout = .milliseconds(20)

        overlayState.isLoading = true
        overlayState.isLoading = false
        overlayState.emptyState = emptyStateContent()

        try? await Task.sleep(for: .milliseconds(120))
        XCTAssertTrue(sut.isFullScreenLoaderMounted)
        XCTAssertTrue(sut.isFullScreenLoaderVisible)
    }

    /// The watchdog fires once per load, and in the background it can be spent before the frontend's reports
    /// are handed over. A loader that is still up when the scene comes back gets another round.
    func testBecomingActiveGivesALoaderThatIsStillUpAnotherWatchdogRound() async {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderWatchdogTimeout = .milliseconds(20)
        overlayState.isLoading = true
        overlayState.isLoading = false
        overlayState.emptyState = emptyStateContent()
        try? await Task.sleep(for: .milliseconds(120))
        overlayState.emptyState = nil
        try? await Task.sleep(for: .milliseconds(120))
        XCTAssertTrue(sut.isFullScreenLoaderMounted)

        overlayState.sceneReturnedFromBackground.send()

        await waitUntil { !sut.isFullScreenLoaderMounted }
        XCTAssertFalse(sut.shouldShowStandByView)
    }

    /// Assist opened on a cold launch hides the frontend, so the watchdog can spend its round probing a page
    /// that had nowhere to render. A loader that is still up once Assist closes gets another round.
    func testUncoveringTheFrontendGivesALoaderThatIsStillUpAnotherWatchdogRound() async {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderWatchdogTimeout = .milliseconds(20)
        overlayState.isLoading = true
        overlayState.isLoading = false
        overlayState.emptyState = emptyStateContent()
        try? await Task.sleep(for: .milliseconds(120))
        overlayState.emptyState = nil
        try? await Task.sleep(for: .milliseconds(120))
        XCTAssertTrue(sut.isFullScreenLoaderMounted)

        overlayState.frontendUncovered.send()

        await waitUntil { !sut.isFullScreenLoaderMounted }
        XCTAssertFalse(sut.shouldShowStandByView)
    }

    /// A navigation that is still in flight has not failed yet: the watchdog only counts down once the
    /// document itself has finished, so a slow load keeps the loader rather than exposing a blank web view.
    func testWatchdogDoesNotDismissStandbyLoaderWhileTheNavigationIsStillRunning() async {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderWatchdogTimeout = .milliseconds(20)

        overlayState.isLoading = true

        try? await Task.sleep(for: .milliseconds(120))
        XCTAssertTrue(sut.isFullScreenLoaderMounted)
        XCTAssertTrue(sut.isFullScreenLoaderVisible)
    }

    func testDismissingStandbyLoaderUncoversTheFrontendWebView() {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.fade(to: 1, reduceMotion: true)
        sut.loaderMinimumDurationElapsed = true
        XCTAssertTrue(sut.isWebViewCoveredByStandBy)
        XCTAssertEqual(sut.webViewContentOpacity, 0)

        overlayState.connectionState = .loaded

        XCTAssertFalse(sut.isWebViewCoveredByStandBy)
        XCTAssertEqual(sut.webViewContentOpacity, 1)
    }

    func testANewLoadCycleCoversTheFrontendWebViewAgain() {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.fade(to: 1, reduceMotion: true)
        sut.loaderMinimumDurationElapsed = true
        overlayState.connectionState = .loaded
        XCTAssertFalse(sut.isWebViewCoveredByStandBy)

        overlayState.isLoading = true

        XCTAssertTrue(sut.isWebViewCoveredByStandBy)
        XCTAssertEqual(sut.webViewContentOpacity, 0)
    }

    func testForceDismissUncoversTheFrontendWebView() {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.fade(to: 1, reduceMotion: true)

        sut.forceDismissStandByView()

        XCTAssertFalse(sut.isWebViewCoveredByStandBy)
        XCTAssertEqual(sut.webViewContentOpacity, 1)
    }

    func testForceDismissHidesStandbyLoaderRegardlessOfConnectionState() {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        XCTAssertTrue(sut.shouldShowStandByView)

        sut.forceDismissStandByView()

        XCTAssertFalse(sut.isFullScreenLoaderVisible)
        XCTAssertFalse(sut.shouldShowStandByView)
    }

    func testCleanCacheAndReloadClearsFrontendAssetCacheThenResetsFrontend() {
        let previousHandler = Current.websiteDataStoreHandler
        defer { Current.websiteDataStoreHandler = previousHandler }
        let handler = FakeWebsiteDataStoreHandler()
        Current.websiteDataStoreHandler = handler

        let overlayState = WebFrontendOverlayState()
        overlayState.showsNoActiveURL = true
        let sut = HomeAssistantViewModel(
            server: Server.fake(),
            overlayState: overlayState
        )
        let initialResetID = sut.webViewResetID

        sut.cleanCacheAndReload()

        XCTAssertEqual(handler.cleanCacheCallCount, 1)
        XCTAssertEqual(handler.lastDataTypes, WebsiteDataStoreHandlerImpl.frontendAssetDataTypes)

        handler.invokePendingCompletion()

        XCTAssertNotEqual(sut.webViewResetID, initialResetID)
        XCTAssertFalse(overlayState.showsNoActiveURL)
        XCTAssertTrue(sut.isFullScreenLoaderMounted)
    }

    func testPullToRefreshReloadsWithoutCleaningTheFrontendCache() {
        let previousHandler = Current.websiteDataStoreHandler
        let previousDate = Current.date
        defer {
            Current.websiteDataStoreHandler = previousHandler
            Current.date = previousDate
        }
        let handler = FakeWebsiteDataStoreHandler()
        Current.websiteDataStoreHandler = handler
        var now = Date(timeIntervalSince1970: 1000)
        Current.date = { now }
        let sut = HomeAssistantViewModel(server: Server.fake())
        var reloads = 0
        sut.pullToRefreshReload = { _ in reloads += 1 }

        sut.performPullToRefresh(using: nil)
        now.addTimeInterval(10)
        sut.performPullToRefresh(using: nil)

        XCTAssertEqual(reloads, 2)
        XCTAssertEqual(handler.cleanCacheCallCount, 0)
    }

    func testASecondPullToRefreshWithinTenSecondsCleansTheFrontendCacheOnceBeforeReloading() {
        let previousHandler = Current.websiteDataStoreHandler
        let previousDate = Current.date
        defer {
            Current.websiteDataStoreHandler = previousHandler
            Current.date = previousDate
        }
        let handler = FakeWebsiteDataStoreHandler()
        Current.websiteDataStoreHandler = handler
        var now = Date(timeIntervalSince1970: 1000)
        Current.date = { now }
        let sut = HomeAssistantViewModel(server: Server.fake())
        var reloads = 0
        sut.pullToRefreshReload = { _ in reloads += 1 }

        sut.performPullToRefresh(using: nil)
        now.addTimeInterval(9)
        sut.performPullToRefresh(using: nil)

        XCTAssertEqual(reloads, 1)
        XCTAssertEqual(handler.cleanCacheCallCount, 1)
        XCTAssertEqual(handler.lastDataTypes, WebsiteDataStoreHandlerImpl.frontendAssetDataTypes)

        handler.invokePendingCompletion()

        XCTAssertEqual(reloads, 2)

        now.addTimeInterval(1)
        sut.performPullToRefresh(using: nil)

        XCTAssertEqual(reloads, 3)
        XCTAssertEqual(handler.cleanCacheCallCount, 1)
    }

    func testWatchdogUncoversTheFrontendWhenItsPageHasRenderedSomething() async {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderWatchdogTimeout = .milliseconds(20)
        let controller = webViewController(overlayState: overlayState, hasRenderedFrontend: true)
        controller.blankFrontendRecoveryAttempts = WebViewController.maximumBlankFrontendRecoveryAttempts
        sut.webViewController = controller

        overlayState.isLoading = true
        overlayState.isLoading = false

        await waitUntil { !sut.isFullScreenLoaderMounted }
        XCTAssertFalse(sut.shouldShowStandByView)
        XCTAssertEqual(controller.blankFrontendRecoveryAttempts, 0)
    }

    func testWatchdogLeavesTheNoActiveURLStateAlone() async {
        let overlayState = WebFrontendOverlayState()
        overlayState.showsNoActiveURL = true
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderWatchdogTimeout = .milliseconds(20)
        let controller = webViewController(overlayState: overlayState, hasRenderedFrontend: false)
        sut.webViewController = controller

        overlayState.isLoading = true
        overlayState.isLoading = false

        try? await Task.sleep(for: .milliseconds(150))
        XCTAssertEqual(controller.blankFrontendRecoveryAttempts, 0)
        XCTAssertTrue(sut.isFullScreenLoaderMounted)
    }

    func testWatchdogRecoversABlankPageInsteadOfUncoveringIt() async {
        let previousHandler = Current.websiteDataStoreHandler
        defer { Current.websiteDataStoreHandler = previousHandler }
        Current.websiteDataStoreHandler = FakeWebsiteDataStoreHandler()

        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            initialPath: "/lovelace/0",
            overlayState: overlayState
        )
        sut.loaderWatchdogTimeout = .milliseconds(20)
        let controller = webViewController(overlayState: overlayState, hasRenderedFrontend: false)
        sut.webViewController = controller

        overlayState.isLoading = true
        overlayState.isLoading = false

        await waitUntil { controller.blankFrontendRecoveryAttempts == 1 }
        XCTAssertNil(sut.initialPath)
        XCTAssertTrue(sut.isFullScreenLoaderMounted)
        XCTAssertTrue(sut.shouldShowStandByView)
    }

    func testWatchdogShowsTheEmptyStateWhenABlankPageIsBeyondRecovery() async {
        let previousFlightGreetings = Current.settingsStore.flightGreetingsEnabled
        defer { Current.settingsStore.flightGreetingsEnabled = previousFlightGreetings }
        Current.settingsStore.flightGreetingsEnabled = false

        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderWatchdogTimeout = .milliseconds(20)
        let controller = webViewController(overlayState: overlayState, hasRenderedFrontend: false)
        controller.blankFrontendRecoveryAttempts = WebViewController.maximumBlankFrontendRecoveryAttempts
        sut.webViewController = controller

        overlayState.isLoading = true
        overlayState.isLoading = false

        await waitUntil { overlayState.emptyState != nil }
        XCTAssertEqual(overlayState.emptyState?.style, .disconnected)
        XCTAssertTrue(sut.shouldShowStandByView)
    }

    func testTheFrontendIsVisibleOnceTheLoaderFinishesFadingOut() async {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderMinimumDurationElapsed = true

        overlayState.connectionState = .loaded

        await waitUntil { !sut.isFullScreenLoaderMounted }
        XCTAssertEqual(sut.webViewContentOpacity, 1)
    }

    func testWatchdogLeavesABlankPageToAnEmptyStateThatArrivesWhileItProbes() async {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        sut.loaderWatchdogTimeout = .milliseconds(20)
        let content = emptyStateContent()
        let probed = expectation(description: "page probed")
        let controller = FrontendView(server: Server.fake(), overlayState: overlayState).makeWebViewController()
        controller.hasRenderedFrontendCheck = { completion in
            overlayState.emptyState = content
            completion(false)
            probed.fulfill()
        }
        sut.webViewController = controller

        overlayState.isLoading = true
        overlayState.isLoading = false

        await fulfillment(of: [probed], timeout: 5)
        XCTAssertEqual(controller.blankFrontendRecoveryAttempts, 0)
        XCTAssertTrue(sut.isFullScreenLoaderMounted)
    }

    func testUncoveringTheFrontendMakesItVisibleWhenItsFadeNeverRan() {
        let overlayState = WebFrontendOverlayState()
        let sut = HomeAssistantViewModel(
            server: server(version: .frontendLoadedExternalBus),
            overlayState: overlayState
        )
        XCTAssertEqual(sut.webViewContentOpacity, 0)

        sut.forceDismissStandByView()

        XCTAssertEqual(sut.webViewContentOpacity, 1)
    }

    private func webViewController(
        overlayState: WebFrontendOverlayState,
        hasRenderedFrontend: Bool
    ) -> WebViewController {
        let controller = FrontendView(server: Server.fake(), overlayState: overlayState).makeWebViewController()
        controller.hasRenderedFrontendCheck = { $0(hasRenderedFrontend) }
        return controller
    }

    private func server(version: Version) -> Server {
        Server.fake { info in
            info.version = version
        }
    }

    private func emptyStateContent() -> WebFrontendOverlayState.EmptyStateContent {
        WebFrontendOverlayState.EmptyStateContent(
            style: .disconnected,
            server: Server.fake(),
            showsErrorDetailsButton: false,
            availableReauthURLTypes: [],
            retryAction: {},
            settingsAction: {},
            errorDetailsAction: {},
            reauthAction: { _ in },
            certificateAction: {},
            dismissAction: {}
        )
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

private final class FakeWebsiteDataStoreHandler: WebsiteDataStoreHandlerProtocol {
    private(set) var cleanCacheCallCount = 0
    private(set) var lastDataTypes: Set<String>?
    private var pendingCompletion: (() -> Void)?

    func cleanCache(dataTypes: Set<String>, completion: (() -> Void)?) {
        cleanCacheCallCount += 1
        lastDataTypes = dataTypes
        pendingCompletion = completion
    }

    func cleanFrontendAssetCacheIfNeeded(completion: ((Bool) -> Void)?) {}

    func invokePendingCompletion() {
        let completion = pendingCompletion
        pendingCompletion = nil
        completion?()
    }
}
