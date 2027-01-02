import Foundation
import PromiseKit
import Shared
import SwiftUI

/// App coordinator for the primary web view, owned by `ContainerView` — the SwiftUI replacement for
/// `WebViewWindowController`'s presentation duties. It drives the active `WebFrontend` (published by the
/// `WebFrontendView`) and routes server/onboarding changes through `OnboardingStateObservable` via hooks.
final class AppContainerCoordinator: AppCoordinator {
    weak var frontend: (any WebFrontend)?
    /// Per-window camera presenter on macOS so overlays in separate windows stay isolated across rebuilds.
    lazy var windowCameraOverlayPresenter = CameraOverlayPresenter()

    /// One coordinator per frontend scene, so this is where a scene learns which server it is showing.
    private let themeModeApplier: FrontendThemeModeApplier

    init(themeModeApplier: FrontendThemeModeApplier = .shared) {
        self.themeModeApplier = themeModeApplier
    }

    /// This scene's Settings presenter, set by `ContainerView`. Each window has its own, so a request
    /// presented through here only reaches the window it came from.
    weak var settingsPresenter: AppSettingsPresenter?

    /// Set by `ContainerView` to drive `OnboardingStateObservable` (the screen/server source of truth).
    var onOpenServer: ((Server) -> Void)?
    var onSetup: (() -> Void)?
    /// Set by `ContainerView` to present Settings as a sheet over the web view (non-Catalyst).
    var onShowSettings: (() -> Void)?
    /// Set by `ContainerView` to present Assist settings as a sheet over the web view.
    var onShowAssistSettings: (() -> Void)?
    /// Set by `ContainerView` to present the download manager (iOS 17+) as a sheet over the web view.
    var onShowDownloadManager: ((DownloadManagerViewModel) -> Void)?
    /// Set by `ContainerView` to present the forced onboarding-permissions decision as a full-screen cover.
    var onShowOnboardingPermissions: ((Server, [OnboardingPermissionsNavigationViewModel.StepID]) -> Void)?

    /// Seals for in-flight `open(server:)` requests, keyed by server. Keyed + arrayed so concurrent opens
    /// (same or different servers) don't overwrite each other and leave callers hanging.
    private var pendingOpens: [Identifier<Server>: [(any WebFrontend) -> Void]] = [:]

    /// The page this window was asked for with, when that arrived before the hooks were set.
    private var pendingPage: NewWindowPage?

    /// Sets the hooks above. Built in the view they would capture it, and with it the `@State` holding this.
    @MainActor
    func bind(state: OnboardingStateObservable, viewModel: ContainerViewModel, appSettings: AppSettingsPresenter) {
        settingsPresenter = appSettings
        appSettings.appCoordinator = self
        onOpenServer = { [weak state] in state?.showWebView(for: $0) }
        onSetup = { [weak state] in state?.reevaluate() }
        state.onApplyKioskDashboard = { [weak self] in
            (self?.frontend as? WebViewController)?.applyKioskDashboard()
        }
        onShowSettings = { [weak appSettings] in appSettings?.presentSettings() }
        onShowAssistSettings = { [weak viewModel] in viewModel?.presentAssistSettings() }
        onShowDownloadManager = { [weak viewModel] in viewModel?.presentDownloadManager($0) }
        onShowOnboardingPermissions = { [weak viewModel] in
            viewModel?.presentOnboardingPermissions(server: $0, steps: $1)
        }
        if let page = pendingPage {
            pendingPage = nil
            open(page)
        }
    }

    /// Called by `ContainerView` whenever the active `WebFrontendView` (re)creates its frontend.
    /// Resolves every pending `open(server:)` for the server whose frontend just appeared.
    func setFrontend(_ frontend: any WebFrontend) {
        self.frontend = frontend
        // The coordinator is not isolated, but every presentation duty it has already runs on the main queue.
        MainActor.assumeIsolated {
            if Current.isMac, let controller = frontend as? WebViewController {
                controller.windowCameraOverlayPresenter = windowCameraOverlayPresenter
            }
            themeModeApplier.frontend(for: frontend.server.identifier, showingIn: { [weak self] in
                self?.window?.windowScene
            })
        }
        let seals = pendingOpens.removeValue(forKey: frontend.server.identifier) ?? []
        seals.forEach { $0(frontend) }
    }

    var window: PlatformWindow? { frontend?.presentationWindow }

    #if os(macOS)
    /// The controller every presentation of this window hangs off: the window's own content controller,
    /// or the frontmost window's when the frontend is not on screen yet.
    private var presentationRoot: NSViewController? {
        (window ?? NSApp.keyWindow ?? NSApp.mainWindow)?.contentViewController
    }

    var presentedViewController: NSViewController? {
        var current = presentationRoot
        while let next = current?.presentedSheets.last {
            current = next.sheetContentController
        }
        // A sheet SwiftUI put up itself (the server picker) is not in the stack above, but is still on top.
        return current?.foreignSheetContentController ?? current
    }

    func present(_ viewController: NSViewController, animated: Bool, completion: (() -> Void)?) {
        presentedViewController?.presentSheet(viewController)
        completion?()
    }

    func present(alert: AppAlert) {
        // An alert goes on whichever window is showing on top of this one's content: a sheet that is up
        // is a window of its own, and the alert belongs on it rather than behind it.
        alert.present(on: window?.attachedSheet ?? window ?? NSApp.keyWindow)
    }
    #else
    /// The controller every presentation of this scene hangs off. Falls back to the active scene's key
    /// window because a full-screen presentation detaches the frontend's own view, which would otherwise
    /// leave us with no way to reach — or clear — what is on screen.
    private var presentationRoot: UIViewController? {
        if let root = window?.rootViewController {
            return root
        }
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        let keyWindow = scene?.windows.first { $0.isKeyWindow } ?? scene?.windows.first
        return keyWindow?.rootViewController
    }

    var presentedViewController: UIViewController? {
        var current = presentationRoot
        while let next = current?.presentedViewController {
            current = next
        }
        return current
    }

    func present(_ viewController: UIViewController, animated: Bool, completion: (() -> Void)?) {
        presentedViewController?.present(viewController, animated: animated, completion: completion)
    }

    func present(alert: AppAlert) {
        present(alert.makeAlertController())
    }
    #endif

    func show(alert: ServerAlert) {
        frontend?.show(alert: alert)
    }

    func showSettings() {
        // On Catalyst with multiple scenes, Settings is its own window; otherwise `ContainerView` presents
        // it as a sheet over the web view.
        if Current.sceneManager.supportsMultipleScenes, Current.isMac {
            Current.sceneManager.activateAnyScene(for: .settings)
        } else {
            onShowSettings?()
        }
    }

    func showAssistSettings() {
        onShowAssistSettings?()
    }

    func showDownloadManager(_ viewModel: DownloadManagerViewModel) {
        onShowDownloadManager?(viewModel)
    }

    func showOnboardingPermissions(server: Server, steps: [OnboardingPermissionsNavigationViewModel.StepID]) {
        onShowOnboardingPermissions?(server, steps)
    }

    @discardableResult
    func open(server: Server) -> Guarantee<any WebFrontend> {
        if let current = frontend, current.server.identifier == server.identifier {
            return .value(current)
        }
        let (promise, seal) = Guarantee<any WebFrontend>.pending()
        pendingOpens[server.identifier, default: []].append(seal)
        onOpenServer?(server)
        return promise
    }

    /// Opens the page this window was asked for with, when its activity names one.
    @MainActor
    func openPage(of activity: NSUserActivity) {
        guard let page = NewWindowPage(activity: activity) else { return }
        // The activity can arrive before the view appears, when there is nothing to switch servers with.
        guard onOpenServer != nil else {
            pendingPage = page
            return
        }
        open(page)
    }

    /// Goes to the page without clearing the screen as a link does: this window was just opened, with
    /// nothing presented yet, and clearing would close what is presented in the other windows.
    @MainActor
    private func open(_ page: NewWindowPage) {
        guard let server = Current.servers.all.first(where: { $0.identifier.rawValue == page.serverId }) else {
            return
        }
        // The page is what the user asked for, so switching home by location must not replace it.
        LocationBasedServerSwitcher.shared.deepLinkWillOpen()
        let destination = AppConstants.normalizedNavigationDestination(page.path)
        Task { @MainActor [weak self] in
            guard let self, let url = await server.webviewURL(from: destination) else { return }
            open(server: server).done { $0.open(inline: url, avoidUnnecessaryReload: true) }
        }
    }

    func activate(server: Server) {
        if let current = frontend, current.server.identifier == server.identifier {
            // Already showing this server, so `open(server:)` would be a no-op: send the frontend back to
            // the root instead, so activating the server again recovers a user stuck on a broken screen.
            current.navigateToRoot()
        } else {
            // Switching servers rebuilds the web view, which lands on the server root on its own.
            open(server: server)
        }
    }

    func selectServer(prompt: ServerSelectPrompt?, zoomsFromStandBy: Bool, completion: @escaping (Server) -> Void) {
        // The picker is the Settings sheet at its medium detent, so anything already presented (Settings
        // itself, What's New, …) would swallow it — clear the screen first. Presenting is deferred by a
        // runloop hop so a sheet that was just torn down can't swallow the one replacing it.
        dismissPresentedContent { [weak self] in
            DispatchQueue.main.async {
                self?.settingsPresenter?.presentServerSelection(
                    .init(prompt: prompt, zoomsFromStandBy: zoomsFromStandBy, onSelect: completion)
                )
            }
        }
    }

    func presentInvitation(url inviteURL: URL?) {
        guard let inviteURL else { return }
        guard let frontend else {
            Current.appSessionValues.inviteURL = inviteURL
            return
        }
        let onboardingView = OnboardingNavigationView(
            onboardingStyle: .secondary,
            prefillURL: inviteURL,
            shouldDismissOnSuccess: true
        )
        // An invite link opens the app to launch something, so it takes over from whatever is on screen.
        dismissPresentedContent {
            frontend.presentOverlayController(
                controller: onboardingView.embeddedInHostingController(),
                animated: true
            )
        }
    }

    func dismissPresentedContent(completion: (() -> Void)?) {
        // Clear the SwiftUI bindings before dismissing their controllers: left at `true` they strand the
        // presentation state and block whatever wants to be presented next.
        AppPresentationDismisser.shared.dismissAll()

        // Dismissing from the root tears down the whole presentation chain, SwiftUI sheets included. The
        // frontend's own overlays are the fallback for a link handled before there is a scene root.
        #if os(macOS)
        if let root = presentationRoot, !root.presentedSheets.isEmpty {
            root.dismissPresentedSheets()
            completion?()
            return
        }
        #else
        if let root = presentationRoot, root.presentedViewController != nil {
            root.dismiss(animated: true, completion: completion)
            return
        }
        #endif
        if let frontend {
            frontend.dismissOverlayController(animated: true, completion: completion)
        } else {
            completion?()
        }
    }

    func setup() {
        onSetup?()
    }

    func open(
        from: OpenSource,
        server: Server,
        urlString openUrlRaw: String,
        skipConfirm: Bool,
        avoidUnnecessaryReload: Bool,
        isComingFromAppIntent: Bool
    ) {
        // Accept the same destination forms anywhere a url is opened (notifications, deep links,
        // Live Activities, …): slash-less HA paths and the app's own navigate deep link resolve to
        // an internal path; external URLs pass through untouched.
        let openUrl = AppConstants.normalizedNavigationDestination(openUrlRaw)
        Task { @MainActor [weak self] in
            guard let self else { return }
            await open(
                from: from,
                server: server,
                urlString: openUrl,
                webviewURL: server.webviewURL(from: openUrl),
                externalURL: URL(string: openUrl),
                skipConfirm: skipConfirm,
                avoidUnnecessaryReload: avoidUnnecessaryReload,
                isComingFromAppIntent: isComingFromAppIntent
            )
        }
    }

    func openSelectingServer(
        from: OpenSource,
        urlString openUrlRaw: String,
        skipConfirm: Bool,
        queryParameters: [URLQueryItem]?,
        isComingFromAppIntent: Bool
    ) {
        let serverNameOrId = queryParameters?.first { $0.name == "server" }?.value
        let avoidUnnecessaryReload = queryParameters?
            .first { $0.name == "avoidUnnecessaryReload" }?.value
            .flatMap(Bool.init) ?? false
        let servers = Current.servers.all

        if let first = servers.first, servers.count == 1 || serverNameOrId != nil {
            let matched = servers.first {
                $0.info.name.lowercased() == serverNameOrId?.lowercased()
                    || $0.identifier.rawValue == serverNameOrId
            }
            let target = (serverNameOrId == nil || serverNameOrId == "default") ? first : (matched ?? first)
            open(
                from: from,
                server: target,
                urlString: openUrlRaw,
                skipConfirm: skipConfirm,
                avoidUnnecessaryReload: avoidUnnecessaryReload,
                isComingFromAppIntent: isComingFromAppIntent
            )
        } else if servers.count > 1 {
            selectServer(prompt: skipConfirm ? nil : from.serverSelectPrompt(with: openUrlRaw)) {
                [weak self] server in
                self?.open(
                    from: from,
                    server: server,
                    urlString: openUrlRaw,
                    skipConfirm: true,
                    avoidUnnecessaryReload: avoidUnnecessaryReload,
                    isComingFromAppIntent: isComingFromAppIntent
                )
            }
        }
    }

    private func navigate(to url: URL, on server: Server, avoidUnnecessaryReload: Bool, isComingFromAppIntent: Bool) {
        open(server: server).done { [weak self] frontend in
            let performNavigation = {
                if isComingFromAppIntent {
                    frontend.openPanel(url)
                } else {
                    frontend.open(inline: url, avoidUnnecessaryReload: avoidUnnecessaryReload)
                }
            }
            guard let self else {
                performNavigation()
                return
            }
            // Everything on screen has to go first, not just the frontend's own overlays: a SwiftUI sheet
            // left up would hide the navigation entirely and make the link look ignored. Navigating only
            // once it's gone also keeps the sheet's teardown (which can refresh a stale web view) from
            // landing on top of the destination.
            dismissPresentedContent(completion: performNavigation)
        }
    }

    private func open(
        from: OpenSource,
        server: Server,
        urlString openUrlRaw: String,
        webviewURL: URL?,
        externalURL: URL?,
        skipConfirm: Bool,
        avoidUnnecessaryReload: Bool,
        isComingFromAppIntent: Bool
    ) {
        guard webviewURL != nil || externalURL != nil else { return }

        let triggerOpen = { [weak self] in
            guard let self else { return }
            if let webviewURL {
                navigate(
                    to: webviewURL,
                    on: server,
                    avoidUnnecessaryReload: avoidUnnecessaryReload,
                    isComingFromAppIntent: isComingFromAppIntent
                )
            } else if let externalURL {
                openURLInBrowser(externalURL, presentedViewController)
            }
        }

        guard prefs.bool(forKey: "confirmBeforeOpeningUrl"), !skipConfirm else {
            triggerOpen()
            return
        }

        present(alert: AppAlert(
            title: L10n.Alerts.OpenUrlFromNotification.title,
            message: from.message(with: openUrlRaw),
            actions: [
                .init(title: L10n.cancelLabel, style: .cancel),
                .init(title: L10n.alwaysOpenLabel) {
                    prefs.set(false, forKey: "confirmBeforeOpeningUrl")
                    triggerOpen()
                },
                .init(title: L10n.openLabel, isPreferred: true) { triggerOpen() },
            ]
        ))
    }
}
