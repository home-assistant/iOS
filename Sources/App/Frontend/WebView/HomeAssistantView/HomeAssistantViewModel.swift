import Combine
import PromiseKit
import Shared
import SwiftUI
import UIKit
@preconcurrency import WebKit

@MainActor
final class HomeAssistantViewModel: ObservableObject {
    private enum Constants {
        static let minimumLoaderDuration: Duration = {
            if Current.isCatalyst {
                .seconds(0.8)
            } else {
                .seconds(1.2)
            }
        }()

        static let loaderFadeOutDuration: Duration = .seconds(0.4)
        /// How long the loader may stay up once the navigation itself has finished before the app stops
        /// waiting for a frontend connection state that may never arrive. Comfortably longer than the
        /// empty-state grace period (`SettingsStore.webViewEmptyStateTimeout`, five seconds by default), so a
        /// genuine disconnection still gets to surface as the empty state rather than as a bare web view.
        static let loaderWatchdogTimeout: Duration = .seconds(10)
        /// Upper bound for the pull distance; the observer shortens it on viewports too short to reach it
        /// in a single swipe, such as iPhone landscape.
        static let pullToRefreshMaximumThreshold: CGFloat = 148
        /// A second pull-to-refresh this soon after the previous one also clears the frontend cache, since the
        /// plain reload evidently did not fix what the user was looking at.
        static let pullToRefreshCacheResetWindow: TimeInterval = 10
    }

    let server: Server
    private(set) var initialPath: String?
    let overlayState: WebFrontendOverlayState
    let chrome: WebViewChromeState
    let reconnectManager: WebViewReconnectManager
    /// Feeds the App Labs native iOS tab bar; only started once it is on screen.
    let sidebar: MacSidebarViewModel
    /// Lays `sidebar` out as tabs for the App Labs native iOS tab bar.
    let tabBar: NativeTabBarViewModel

    @Published var webViewResetID = UUID()
    @Published var webViewController: WebViewController?
    /// Whether the App Labs native home is on. With it on there is no web frontend at all: no web
    /// view is made, the one there was is let go, and the app's own pages are what is on screen.
    @Published private(set) var isNativeHome: Bool
    /// The app's own pages, as the frontend the app coordinator drives while the native home is on.
    private(set) var nativeFrontend: NativeHomeFrontend?
    @Published var contentOpacity: Double = 0
    @Published var isFullScreenLoaderMounted = true
    @Published var isFullScreenLoaderVisible = true
    /// Separate from `isFullScreenLoaderVisible` so `HomeAssistantView` can uncover the frontend without
    /// animating its opacity, which the overlay's own fade already covers for.
    @Published var isWebViewCoveredByStandBy = true
    @Published var loaderMinimumDurationElapsed = false
    @Published var pullToRefreshProgress: CGFloat = 0
    @Published var isPullToRefreshActive = false

    private let onWebViewController: ((WebViewController) -> Void)?
    private let onNativeFrontend: ((NativeHomeFrontend) -> Void)?
    private weak var appCoordinator: AppCoordinator?

    /// Overridable so tests can exercise the watchdog without waiting out the real timeout.
    var loaderWatchdogTimeout = Constants.loaderWatchdogTimeout
    /// Overridable for the same reason, the first cycle starts in `init` and takes the real value.
    var loaderMinimumDuration = Constants.minimumLoaderDuration
    /// Overridable so tests can see when pull-to-refresh reloads without loading a page or updating sensors.
    var pullToRefreshReload: (WebViewController?) -> Void = { $0?.pullToRefreshActions() }

    // The standby loader remains mounted until both the minimum duration has elapsed and the frontend reconnects.
    // Empty-state content waits for the same minimum duration so transient reload failures don't flash immediately.
    private var loaderCycleID = UUID()
    private var dashboardPaintTask: Task<Void, Never>?
    private var loaderMinimumDurationTask: Task<Void, Never>?
    private var loaderWatchdogTask: Task<Void, Never>?

    // The frontend fires `frontend/loaded` exactly once per page load (it swaps out its `update` method after
    // firing), so reconnects within a living page only report `connected`. Once we've seen `loaded`, `connected`
    // is enough to dismiss the loader. A recreated view model implies a fresh page load, which fires it again.
    private var frontendLoadedOnce = false
    private var reduceMotion = false
    private var pullToRefreshObserver: HomeAssistantPullToRefreshObserver?
    private var lastPullToRefreshDate: Date?
    private var cancellables = Set<AnyCancellable>()

    init(
        server: Server,
        initialPath: String? = nil,
        overlayState: WebFrontendOverlayState? = nil,
        chrome: WebViewChromeState? = nil,
        reconnectManager: WebViewReconnectManager? = nil,
        nativeHomeState: NativeHomeState? = nil,
        appCoordinator: AppCoordinator? = nil,
        onWebViewController: ((WebViewController) -> Void)? = nil,
        onNativeFrontend: ((NativeHomeFrontend) -> Void)? = nil
    ) {
        let nativeHomeState = nativeHomeState ?? .shared
        self.server = server
        self.initialPath = initialPath
        self.overlayState = overlayState ?? WebFrontendOverlayState()
        self.chrome = chrome ?? WebViewChromeState()
        self.reconnectManager = reconnectManager ?? WebViewReconnectManager()
        self.onWebViewController = onWebViewController
        self.onNativeFrontend = onNativeFrontend
        self.appCoordinator = appCoordinator
        self.isNativeHome = nativeHomeState.isEnabled
        self.sidebar = MacSidebarViewModel(server: server, overlayState: self.overlayState)
        self.tabBar = NativeTabBarViewModel(
            sidebar: sidebar,
            overlayState: self.overlayState,
            nativeHomeState: nativeHomeState
        )

        bindTabBar()
        bindSidebar()
        bindObservableChildren()
        bindOverlayState()
        beginFullScreenLoaderCycle()

        nativeHomeState.$isEnabled
            .removeDuplicates()
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isEnabled in
                self?.nativeHomeDidChange(isEnabled: isEnabled)
            }
            .store(in: &cancellables)
        if isNativeHome {
            startNativeFrontend()
        }
    }

    deinit {
        dashboardPaintTask?.cancel()
        dashboardPaintTask = nil
        loaderMinimumDurationTask?.cancel()
        loaderWatchdogTask?.cancel()
        // A server switch or a closing window drops this model with its controller still in it. Hosted
        // by a `FrontendView` that controller is retired on dismantle; hosted by the tab bar's slot,
        // nothing else would.
        MainActor.assumeIsolated {
            webViewController?.retireFrontend()
        }
    }

    var webViewIgnoredSafeAreaEdges: Edge.Set {
        overlayState.statusBarColor == nil ? .all : [.horizontal, .bottom]
    }

    var shouldShowStandByView: Bool {
        isFullScreenLoaderMounted || overlayState.emptyState != nil
    }

    /// Whether the stand-by overlay is actually on screen: the no-active-URL block takes over the whole
    /// frontend and replaces it, and the app's own pages have no frontend loading behind them to wait for.
    var isStandByViewVisible: Bool {
        guard shouldShowStandByView, !overlayState.showsNoActiveURL else { return false }
        return !isNativeHome
    }

    var showsDashboardPreview: Bool {
        isStandByViewVisible && overlayState.dashboardPreview != nil &&
            (overlayState.emptyState == nil || overlayState.emptyState?.style == .disconnected)
    }

    var webViewContentOpacity: Double {
        if showsDashboardPreview { return 1 }
        if overlayState.emptyState != nil || isWebViewCoveredByStandBy || isPullToRefreshActive {
            return 0
        }

        guard pullToRefreshProgress > 0 else { return contentOpacity }
        return contentOpacity * Double(1 - min(1, max(0, pullToRefreshProgress)))
    }

    var showsPullToRefresh: Bool {
        pullToRefreshProgress > 0 || isPullToRefreshActive
    }

    var displayedEmptyState: WebFrontendOverlayState.EmptyStateContent? {
        guard let emptyState = overlayState.emptyState else { return nil }
        guard isFullScreenLoaderMounted else { return emptyState }
        return loaderMinimumDurationElapsed ? emptyState : nil
    }

    var standByOpacity: Double {
        overlayState.emptyState == nil && !isFullScreenLoaderVisible ? 0 : 1
    }

    /// On servers that support `frontend/loaded`, the first bootstrap must wait for that event (the frontend's
    /// own launcher screen is still up on plain `connected`).
    private func didReachLoaderReadyState(_ connectionState: FrontEndConnectionState) -> Bool {
        guard server.info.version >= .frontendLoadedExternalBus else {
            return connectionState.isReadyForDisplay
        }
        return connectionState.isReadyForDisplay && frontendLoadedOnce
    }

    func updateReduceMotion(_ reduceMotion: Bool) {
        self.reduceMotion = reduceMotion
    }

    func fade(to opacity: Double, reduceMotion: Bool) {
        updateReduceMotion(reduceMotion)
        guard !reduceMotion else {
            contentOpacity = opacity
            return
        }
        withAnimation(DesignSystem.Animation.easeInOutSlower) {
            contentOpacity = opacity
        }
    }

    func disappear(reduceMotion: Bool) {
        dashboardPaintTask?.cancel()
        dashboardPaintTask = nil
        loaderMinimumDurationTask?.cancel()
        loaderWatchdogTask?.cancel()
        fade(to: 0, reduceMotion: reduceMotion)
    }

    func resetWebFrontend() {
        // The tab bar's slot hosts the controller without a `FrontendView`, so nothing else retires it.
        webViewController?.retireFrontend()
        overlayState.emptyState = nil
        overlayState.showsNoActiveURL = false
        webViewController = nil
        // The native home has no frontend to load in its place.
        guard !isNativeHome else { return }
        beginFullScreenLoaderCycle()
        webViewResetID = UUID()
    }

    // MARK: - The native home

    /// The App Labs native home was switched on or off. On, the web frontend goes for good: its page is
    /// taken down, and nothing keeps its web view. Off, the frontend loads again as at launch.
    func nativeHomeDidChange(isEnabled: Bool) {
        guard isEnabled != isNativeHome else { return }
        isNativeHome = isEnabled
        if isEnabled {
            resetWebFrontend()
            pullToRefreshObserver = nil
            pullToRefreshProgress = 0
            isPullToRefreshActive = false
            // The scene manager hands the last frontend out until there is another, which would keep
            // a retired one's web view for as long as the native home is on.
            Current.sceneManager.forgetRetiredWebViewController()
            startNativeFrontend()
        } else {
            nativeFrontend = nil
            resetWebFrontend()
        }
    }

    private func startNativeFrontend() {
        let frontend = NativeHomeFrontend(viewModel: tabBar.nativeHome) { [weak self] in
            self?.tabBar.showRoot()
        }
        nativeFrontend = frontend
        tabBar.nativeHome.overlayPresenter = frontend
        onNativeFrontend?(frontend)
        // The page the app was last closed on is shown again when it is one of its own. One the
        // web frontend left behind is not: nobody asked for it now, so nothing is said either.
        if let initialPath {
            self.initialPath = nil
            frontend.restore(address: initialPath)
        }
    }

    func cleanCacheAndReload() {
        Current.Log.info("Standby loader stuck; cleaning frontend cache and reloading")
        Current.websiteDataStoreHandler
            .cleanCache(dataTypes: WebsiteDataStoreHandlerImpl.frontendAssetDataTypes) { [weak self] in
                self?.resetWebFrontend()
            }
    }

    func handleWebViewController(_ controller: WebViewController) {
        webViewController = controller
        onWebViewController?(controller)
    }

    /// The frontend wired to this model. Its callbacks hold the model weakly, since the model holds the controller.
    func makeFrontendView() -> FrontendView {
        FrontendView(
            server: server,
            initialPath: initialPath,
            onWebViewController: { [weak self] controller in self?.handleWebViewController(controller) },
            onWebViewLoaded: { [weak self] controller in self?.handleWebViewLoaded(controller) },
            resetFrontendAction: { [weak self] in self?.resetWebFrontend() },
            reconnectManager: reconnectManager,
            overlayState: overlayState
        )
    }

    /// Builds the frontend when the native tab bar hosts it: there the web view lives in a tab slot rather
    /// than in a `FrontendView`, so the slot asks for it the first time it is on screen.
    func ensureWebViewController() {
        // With the native home on, nothing gets a web view, whoever asks.
        guard webViewController == nil, !isNativeHome else { return }
        handleWebViewController(makeFrontendView().makeWebViewController())
    }

    func handleWebViewLoaded(_ controller: WebViewController) {
        guard !Current.isCatalyst else { return }
        pullToRefreshObserver = HomeAssistantPullToRefreshObserver(
            webView: controller.webView,
            maximumThreshold: Constants.pullToRefreshMaximumThreshold,
            onStateChange: { [weak self] progress, isRefreshing in
                self?.pullToRefreshProgress = progress
                self?.isPullToRefreshActive = isRefreshing
            },
            onRefresh: { [weak self, weak controller] in
                self?.performPullToRefresh(using: controller)
            }
        )
    }

    func performPullToRefresh(using controller: WebViewController?) {
        let now = Current.date()
        guard let lastPullToRefreshDate,
              now.timeIntervalSince(lastPullToRefreshDate) < Constants.pullToRefreshCacheResetWindow else {
            lastPullToRefreshDate = now
            pullToRefreshReload(controller)
            return
        }

        self.lastPullToRefreshDate = nil
        Current.Log.info("Pull-to-refresh twice in a row: resetting frontend cache before reload")
        Current.websiteDataStoreHandler
            .cleanCache(dataTypes: WebsiteDataStoreHandlerImpl.frontendAssetDataTypes) { [weak self] in
                self?.pullToRefreshReload(controller)
            }
    }

    /// What the tab bar and the list behind it ask for goes to the frontend, or, with the App Labs
    /// native home on, to the app's own pages: there is no frontend to send anything to then.
    private func bindTabBar() {
        sidebar.onNavigate = { [weak self] path in
            guard let self else { return }
            if isNativeHome {
                // No frontend to send there: the page is the app's own, and the tabs follow it.
                overlayState.currentPath = path
            } else {
                webViewController?.openSidebarPath(path)
            }
        }
        tabBar.appCoordinator = { [weak self] in
            self?.windowCoordinator ?? Current.sceneManager.appCoordinator
        }
        tabBar.onQuickSearch = { [weak self] in
            guard let self else { return }
            if isNativeHome {
                tabBar.nativeHome.showSearch()
            } else {
                webViewController?.webViewGestureHandler.handleGestureAction(.quickSearch)
            }
        }
        tabBar.onAssist = { [weak self] sourceFrame in
            guard let self else { return }
            if isNativeHome {
                tabBar.nativeHome.showAssist()
                return
            }
            guard let webViewController else { return }
            if let sourceFrame {
                webViewController.setAssistZoomOrigin(sourceFrame)
            } else {
                webViewController.presentsNextAssistAsSheet = true
            }
            webViewController.webViewExternalMessageHandler.showAssist(
                server: server,
                pipeline: "",
                autoStartRecording: false
            )
        }
    }

    /// What the list of pages asks for beyond moving between them.
    private func bindSidebar() {
        sidebar.onShowNotifications = { [weak self] in
            guard let self else { return }
            if isNativeHome {
                tabBar.nativeHome.showNotifications()
                return
            }
            guard let webViewController else { return }
            NotificationDrawerToggle(
                evaluateJavaScript: { webViewController.evaluateJavaScript($0, completion: $1) },
                showDrawer: {
                    webViewController.webViewExternalMessageHandler.sendExternalBusCommandWithRetry(
                        command: .showNotifications,
                        payload: nil
                    )
                }
            ).toggle()
        }
        sidebar.readLocalStorage = { [weak self] key, completion in
            guard let webViewController = self?.webViewController else {
                completion(nil)
                return
            }
            webViewController.evaluateJavaScript("window.localStorage.getItem('\(key)')") { result, _ in
                completion(result as? String)
            }
        }
    }

    private func bindObservableChildren() {
        overlayState.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)

        chrome.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)

        tabBar.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    private func bindOverlayState() {
        overlayState.$isLoading
            .sink { [weak self] isLoading in
                if isLoading {
                    // A provisional navigation (initial load, pull-to-refresh, app-side refresh) loads the
                    // document from scratch, so a fresh frontend instance will fire `frontend/loaded` again.
                    self?.frontendLoadedOnce = false
                    self?.beginFullScreenLoaderCycle()
                } else {
                    self?.pullToRefreshObserver?.finishRefreshing()
                    self?.armLoaderWatchdog()
                }
            }
            .store(in: &cancellables)

        overlayState.$connectionState
            .sink { [weak self] connectionState in
                self?.handleConnectionStateChange(connectionState)
            }
            .store(in: &cancellables)

        overlayState.$emptyState
            .sink { [weak self] emptyState in
                self?.updateFullScreenLoaderVisibility(hasEmptyState: emptyState != nil)
            }
            .store(in: &cancellables)

        // The watchdog fires once per load, and in the background or behind Assist it can spend that on a
        // frontend whose reports are held back or that cannot render. A loader that is still up when the
        // frontend is back on screen gets another one.
        overlayState.sceneReturnedFromBackground
            .merge(with: overlayState.frontendUncovered)
            .sink { [weak self] in
                self?.armLoaderWatchdog()
            }
            .store(in: &cancellables)
    }

    private func handleConnectionStateChange(_ connectionState: FrontEndConnectionState) {
        if connectionState == .loaded {
            frontendLoadedOnce = true
        }
        updateFullScreenLoaderVisibility(connectionState: connectionState)
    }

    private func beginFullScreenLoaderCycle() {
        // A load cycle starts optimistic: show the standby loader, hold empty-state content back, and wait for
        // the frontend connection state to confirm whether we can fade the loader away or should show an error.
        let cycleID = UUID()
        dashboardPaintTask?.cancel()
        dashboardPaintTask = nil
        loaderMinimumDurationTask?.cancel()
        loaderWatchdogTask?.cancel()
        isFullScreenLoaderMounted = true
        withAnimation(DesignSystem.Animation.default) {
            isFullScreenLoaderVisible = true
            isWebViewCoveredByStandBy = true
        }
        loaderMinimumDurationElapsed = false
        overlayState.connectionState = .unknown
        loaderCycleID = cycleID
        // Weak, like the two tasks below: holding the model would keep it, and the controller it still
        // holds, alive past its owner for as long as the sleep runs, and keep `deinit` from cancelling
        // anything. Nothing touches `self` before the unwrap for the same reason, an implicit use there
        // captures it strongly regardless.
        let minimumDuration: Duration = Current.settingsStore.localDashboardEnabled ? .zero : loaderMinimumDuration
        loaderMinimumDurationTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: minimumDuration)
            guard let self, !Task.isCancelled, loaderCycleID == cycleID else { return }
            withAnimation(DesignSystem.Animation.default) {
                self.loaderMinimumDurationElapsed = true
            }
            updateFullScreenLoaderVisibility()
        }
    }

    private func finishDashboardPreview(_ cycle: UUID) {
        guard cycle == loaderCycleID, dashboardPaintTask != nil else { return }
        dashboardPaintTask?.cancel()
        dashboardPaintTask = nil
        guard isFullScreenLoaderVisible, overlayState.emptyState == nil,
              didReachLoaderReadyState(overlayState.connectionState) else { return }
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            isWebViewCoveredByStandBy = false
            isFullScreenLoaderVisible = false
            isFullScreenLoaderMounted = false
            contentOpacity = 1
            overlayState.dashboardPreview = nil
        }
        Current.Log.info("Local dashboard: live view visible")
    }

    private func updateFullScreenLoaderVisibility(
        connectionState: FrontEndConnectionState? = nil,
        hasEmptyState: Bool? = nil
    ) {
        guard isFullScreenLoaderMounted, loaderMinimumDurationElapsed else { return }

        if hasEmptyState ?? (overlayState.emptyState != nil) {
            withAnimation(DesignSystem.Animation.default) {
                isFullScreenLoaderVisible = true
                isWebViewCoveredByStandBy = true
            }
            return
        }

        guard isFullScreenLoaderVisible,
              didReachLoaderReadyState(connectionState ?? overlayState.connectionState) else { return }

        if overlayState.dashboardPreview != nil, let webView = webViewController?.webView {
            // frontend/loaded can arrive while the launch screen is still painted.
            // Keep the labelled preview until the panel has had a frame to render.
            guard dashboardPaintTask == nil else { return }
            let cycle = loaderCycleID
            let probe = """
            const frame = () => new Promise(resolve => requestAnimationFrame(resolve));
            const deadline = performance.now() + 1200;
            do {
              let node = document.querySelector("home-assistant");
              for (const tag of ["home-assistant-main", "ha-drawer", "partial-panel-resolver",
                                 "ha-panel-lovelace, ha-panel-home", "hui-root"]) {
                const next = node?.shadowRoot?.querySelector(tag) || node?.querySelector(tag);
                if (next) node = next;
              }
              if (["hui-root", "ha-panel-home"].includes(node?.localName) && node.getBoundingClientRect().width) {
                await frame();
                await frame();
                return true;
              }
              await new Promise(resolve => setTimeout(resolve, 40));
            } while (performance.now() < deadline);
            return false;
            """
            dashboardPaintTask = Task { [weak self] in
                try? await Task.sleep(for: .milliseconds(1500))
                guard !Task.isCancelled else { return }
                self?.finishDashboardPreview(cycle)
            }
            webView.callAsyncJavaScript(probe, arguments: [:], in: nil, in: .page) { [weak self] _ in
                self?.finishDashboardPreview(cycle)
            }
            return
        }

        let finishingCycleID = loaderCycleID
        isWebViewCoveredByStandBy = false
        withAnimation(DesignSystem.Animation.default) {
            isFullScreenLoaderVisible = false
        }

        Task { @MainActor [weak self] in
            try? await Task.sleep(for: Constants.loaderFadeOutDuration)
            guard let self, loaderCycleID == finishingCycleID, !isFullScreenLoaderVisible else { return }
            isFullScreenLoaderMounted = false
            overlayState.dashboardPreview = nil
            ensureWebViewVisible()
        }
    }

    /// The loader only ever comes down on a frontend connection state, and that report can go missing: the
    /// frontend announces `frontend/loaded` exactly once per page load, and a document restored from WebKit's
    /// page cache never announces itself again (`handleFrontendRestoredFromPageCache` covers that, but only
    /// while the frontend was connected when the page was cached). The frontend behind the loader is alive in
    /// those cases, so once the navigation itself has finished, wait a bounded amount of time for a connection
    /// state and then get out of the user's way rather than covering a working frontend indefinitely.
    private func armLoaderWatchdog() {
        guard isFullScreenLoaderMounted else { return }
        let cycleID = loaderCycleID
        loaderWatchdogTask?.cancel()
        let timeout = loaderWatchdogTimeout
        loaderWatchdogTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: timeout)
            guard let self, !Task.isCancelled, loaderCycleID == cycleID, isFullScreenLoaderMounted,
                  !overlayState.isLoading, overlayState.emptyState == nil,
                  !overlayState.showsNoActiveURL else { return }
            Current.Log.error("Standby loader stuck with no frontend report after loading, checking the page")
            await uncoverFrontendOrRecover(cycleID: cycleID)
        }
    }

    private func uncoverFrontendOrRecover(cycleID: UUID) async {
        guard let webViewController else {
            dismissStandByView()
            return
        }

        let hasRendered = await webViewController.hasRenderedFrontend()

        guard loaderCycleID == cycleID, isFullScreenLoaderMounted, isFullScreenLoaderVisible,
              overlayState.emptyState == nil, !overlayState.showsNoActiveURL else { return }
        guard !hasRendered else {
            webViewController.resetBlankFrontendRecovery()
            dismissStandByView()
            return
        }

        Current.Log.error("Frontend neither reported nor rendered anything, recovering it")
        initialPath = nil
        if !webViewController.recoverFromBlankFrontend() {
            webViewController.showBlankFrontendEmptyState()
        }
    }

    /// Debug escape hatch: repeated taps on the standby logo dismiss the loader without waiting for the
    /// frontend connection state, so the frontend behind it can be inspected (e.g. when a `frontend/loaded`
    /// that never arrives keeps the loader up).
    func forceDismissStandByView() {
        Current.Log.info("Standby loader dismissed manually via logo taps")
        dismissStandByView()
    }

    private func dismissStandByView() {
        dashboardPaintTask?.cancel()
        dashboardPaintTask = nil
        loaderMinimumDurationTask?.cancel()
        loaderWatchdogTask?.cancel()
        loaderMinimumDurationElapsed = true
        isWebViewCoveredByStandBy = false
        withAnimation(DesignSystem.Animation.default) {
            isFullScreenLoaderVisible = false
        }
        isFullScreenLoaderMounted = false
        overlayState.dashboardPreview = nil
        ensureWebViewVisible()
    }

    private func ensureWebViewVisible() {
        guard contentOpacity == 0 else { return }
        fade(to: 1, reduceMotion: reduceMotion)
    }

    private var windowCoordinator: Guarantee<AppCoordinator> {
        if let appCoordinator { return .value(appCoordinator) }
        let window = webViewController?.presentationWindow ?? nativeFrontend?.presentationWindow
        return Current.sceneManager.appCoordinator(for: window?.windowScene)
    }

    func activate(server: Server) {
        windowCoordinator.done { coordinator in
            coordinator.activate(server: server)
        }
    }

    /// Opens the Settings sheet on its compact server picker, activating whatever the user picks. Zooms out of
    /// the stand-by view's server pill, which is the only thing that triggers it.
    func presentServerSelection() {
        windowCoordinator.done { coordinator in
            coordinator.selectServer(prompt: nil, zoomsFromStandBy: true) { server in
                coordinator.activate(server: server)
            }
        }
    }
}
