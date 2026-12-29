import Combine
import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// How the container coordinator routes requests that carry no window of their own: the hooks
/// `ContainerView` installs, links resolved against one or several servers, invite links before and
/// after a frontend exists, and the Settings presenter's picker state.
///
/// `.sharedState`: the tests swap `Current.servers` and `URLOpener.shared`, and write the invite URL
/// and link-confirmation preference.
@Suite(.sharedState)
@MainActor
struct AppContainerCoordinatorRoutingTests {
    private struct World {
        let coordinator: AppContainerCoordinator
        let frontend: MockWebFrontend
        let presenter: AppSettingsPresenter
        let window: UIWindow
        let servers: FakeServerManager
    }

    private func withWorld(serverCount: Int = 1, _ body: (World) async throws -> Void) async rethrows {
        let previousServers = Current.servers
        let previousOpener = URLOpener.shared
        let previousConfirm = prefs.object(forKey: "confirmBeforeOpeningUrl")
        let previousBrowser = prefs.object(forKey: "openInBrowser")
        defer {
            Current.servers = previousServers
            URLOpener.shared = previousOpener
            prefs.set(previousConfirm, forKey: "confirmBeforeOpeningUrl")
            prefs.set(previousBrowser, forKey: "openInBrowser")
        }
        let servers = FakeServerManager(initial: serverCount)
        Current.servers = servers
        URLOpener.shared = MockURLOpener()
        prefs.set(false, forKey: "confirmBeforeOpeningUrl")
        prefs.set(OpenInBrowser.Safari.rawValue, forKey: "openInBrowser")

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = UIViewController()
        let frontend = MockWebFrontend(server: servers.all[0], presentationWindow: window)
        let presenter = AppSettingsPresenter()
        let coordinator = AppContainerCoordinator(themeModeApplier: FrontendThemeModeApplier(windowScenes: { [] }))
        coordinator.settingsPresenter = presenter
        presenter.appCoordinator = coordinator
        coordinator.setFrontend(frontend)
        try await body(World(
            coordinator: coordinator,
            frontend: frontend,
            presenter: presenter,
            window: window,
            servers: servers
        ))
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(10)
        while !condition() {
            if Date() > deadline { return false }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        return true
    }

    @Test func hooksReachWhatContainerViewInstalled() async {
        await withWorld { world in
            var calls: [String] = []
            world.coordinator.onShowSettings = { calls.append("settings") }
            world.coordinator.onShowAssistSettings = { calls.append("assist") }
            world.coordinator.onShowDownloadManager = { _ in calls.append("download") }
            world.coordinator.onShowOnboardingPermissions = { _, steps in calls.append("permissions \(steps.count)") }
            world.coordinator.onSetup = { calls.append("setup") }

            world.coordinator.showSettings()
            world.coordinator.showAssistSettings()
            world.coordinator.showDownloadManager(DownloadManagerViewModel())
            world.coordinator.showOnboardingPermissions(server: world.servers.all[0], steps: [])
            world.coordinator.setup()

            #expect(calls == ["settings", "assist", "download", "permissions 0", "setup"])
            #expect(world.coordinator.window === world.window)
            #expect(world.coordinator.presentedViewController === world.window.rootViewController)
        }
    }

    @Test func aCoordinatorWithoutAFrontendFallsBackToTheActiveScene() {
        let coordinator = AppContainerCoordinator(themeModeApplier: FrontendThemeModeApplier(windowScenes: { [] }))
        #expect(coordinator.window == nil)
        // Whatever the host app shows; reading it must not crash.
        _ = coordinator.presentedViewController
    }

    @Test func inviteLinksWaitForAFrontend() async {
        let previousInvite = Current.appSessionValues.inviteURL
        defer { Current.appSessionValues.inviteURL = previousInvite }
        let invite = URL(string: "https://my.home-assistant.io/invite#url=http://ha.local:8123")!

        let coordinator = AppContainerCoordinator(themeModeApplier: FrontendThemeModeApplier(windowScenes: { [] }))
        coordinator.presentInvitation(url: nil)
        coordinator.presentInvitation(url: invite)
        #expect(Current.appSessionValues.inviteURL == invite)

        await withWorld { world in
            world.coordinator.presentInvitation(url: invite)
            await #expect(waitUntil { world.frontend.presentedOverlayControllers.count == 1 })
        }
    }

    @Test func aLinkWithOneServerOpensOnIt() async {
        await withWorld { world in
            world.coordinator.openSelectingServer(
                from: .deeplink,
                urlString: "/lovelace/0",
                skipConfirm: true,
                isComingFromAppIntent: false
            )
            await #expect(waitUntil { !world.frontend.openedInlineURLs.isEmpty })
        }
    }

    @Test func aLinkNamingAServerOpensOnThatServer() async {
        await withWorld(serverCount: 2) { world in
            let target = world.servers.all[1]
            var opened: [Server] = []
            world.coordinator.onOpenServer = { opened.append($0) }
            world.coordinator.openSelectingServer(
                from: .notification,
                urlString: "/config",
                skipConfirm: true,
                queryParameters: [
                    .init(name: "server", value: target.identifier.rawValue),
                    .init(name: "avoidUnnecessaryReload", value: "true"),
                ],
                isComingFromAppIntent: true
            )
            // Another server has to be opened first; the container then hands its frontend over.
            await #expect(waitUntil { opened.map(\.identifier) == [target.identifier] })
            let frontend = MockWebFrontend(server: target, presentationWindow: world.window)
            world.coordinator.setFrontend(frontend)
            await #expect(waitUntil { !frontend.openedPanelURLs.isEmpty })
        }
    }

    @Test func aLinkWithSeveralServersAsksWhichOne() async {
        await withWorld(serverCount: 2) { world in
            world.coordinator.openSelectingServer(
                from: .deeplink,
                urlString: "/lovelace/0",
                skipConfirm: false,
                isComingFromAppIntent: false
            )
            await #expect(waitUntil { world.presenter.isSheetPresented })
            #expect(world.presenter.mode == .serverSelection)
            #expect(world.presenter.selectionRequest?.prompt?.link == "/lovelace/0")

            // Picking the frontend's own server opens the link right away.
            world.presenter.completeServerSelection(world.servers.all[0])
            #expect(!world.presenter.isSheetPresented)
            await #expect(waitUntil { !world.frontend.openedInlineURLs.isEmpty })
        }
    }

    @Test func anExternalLinkOpensInTheBrowser() async throws {
        try await withWorld { world in
            let opener = try #require(URLOpener.shared as? MockURLOpener)
            world.coordinator.open(
                from: .deeplink,
                server: world.servers.all[0],
                urlString: "https://www.home-assistant.io",
                skipConfirm: true,
                isComingFromAppIntent: false
            )
            await #expect(waitUntil { !opener.openedURLs.isEmpty })
        }
    }

    @Test func thePresenterMovesBetweenPickerAndSettings() async {
        await withWorld { world in
            let presenter = world.presenter
            presenter.presentServerSelection(.init(prompt: nil, zoomsFromStandBy: false, onSelect: { _ in }))
            presenter.showFullSettings()
            #expect(presenter.mode == .full)
            #expect(presenter.detent == .large)
            presenter.showServerSelection()
            #expect(presenter.mode == .serverSelection)
            #expect(presenter.detent == .medium)

            // Without a request the picked server is activated through the coordinator.
            presenter.sheetDismissed()
            presenter.isSheetPresented = false
            presenter.sheetDismissed()
            var opened: [Server] = []
            world.coordinator.onOpenServer = { opened.append($0) }
            presenter.completeServerSelection(world.servers.all[0])
            // The frontend already shows that server, so it goes back to its root instead.
            #expect(world.frontend.navigateToRootCallCount == 1)
            #expect(opened.isEmpty)
        }
    }

    // MARK: - Presentation

    /// Runs an alert action's handler, as tapping its button would.
    private func perform(_ title: String, in alert: UIAlertController) throws {
        let action = try #require(alert.actions.first { $0.title == title })
        typealias Handler = @convention(block) (UIAlertAction) -> Void
        let block = try #require(action.value(forKey: "handler"))
        unsafeBitCast(block as AnyObject, to: Handler.self)(action)
    }

    @Test func linksAreConfirmedFirstWhenTheSettingAsksForIt() async throws {
        try await withWorld { world in
            world.window.isHidden = false
            defer {
                world.window.rootViewController?.dismiss(animated: false)
                world.window.isHidden = true
            }
            prefs.set(true, forKey: "confirmBeforeOpeningUrl")
            let root = try #require(world.window.rootViewController)

            world.coordinator.open(
                from: .deeplink,
                server: world.servers.all[0],
                urlString: "/lovelace/first",
                skipConfirm: false,
                isComingFromAppIntent: false
            )
            await #expect(waitUntil { root.presentedViewController is UIAlertController })
            let alert = try #require(root.presentedViewController as? UIAlertController)
            #expect(alert.title == L10n.Alerts.OpenUrlFromNotification.title)
            #expect(alert.actions.map(\.title) == [L10n.cancelLabel, L10n.alwaysOpenLabel, L10n.openLabel])
            #expect(world.frontend.openedInlineURLs.isEmpty)

            try perform(L10n.openLabel, in: alert)
            await #expect(waitUntil { world.frontend.openedInlineURLs.map(\.path) == ["/lovelace/first"] })
            #expect(prefs.bool(forKey: "confirmBeforeOpeningUrl"))

            // "Always open" opens it and stops asking.
            root.dismiss(animated: false)
            await #expect(waitUntil { root.presentedViewController == nil })
            world.coordinator.open(
                from: .deeplink,
                server: world.servers.all[0],
                urlString: "/lovelace/second",
                skipConfirm: false,
                isComingFromAppIntent: false
            )
            await #expect(waitUntil { root.presentedViewController is UIAlertController })
            let second = try #require(root.presentedViewController as? UIAlertController)
            try perform(L10n.alwaysOpenLabel, in: second)
            await #expect(waitUntil { world.frontend.openedInlineURLs.map(\.path).last == "/lovelace/second" })
            #expect(!prefs.bool(forKey: "confirmBeforeOpeningUrl"))
        }
    }

    @Test func presentationsHangOffTheTopmostController() async throws {
        try await withWorld { world in
            world.window.isHidden = false
            defer {
                world.window.rootViewController?.dismiss(animated: false)
                world.window.isHidden = true
            }
            let root = try #require(world.window.rootViewController)
            let first = UIViewController()
            world.coordinator.present(first, animated: false, completion: nil)
            #expect(root.presentedViewController === first)
            #expect(world.coordinator.presentedViewController === first)

            let second = UIViewController()
            await #expect(waitUntil { first.view.window != nil })
            world.coordinator.present(second, animated: false, completion: nil)
            await #expect(waitUntil { first.presentedViewController === second })
            #expect(world.coordinator.presentedViewController === second)

            // Dismissing tears down the whole chain from the root.
            var completed = false
            world.coordinator.dismissPresentedContent { completed = true }
            await #expect(waitUntil { completed && root.presentedViewController == nil })
            #expect(world.frontend.dismissOverlayControllerCallCount == 0)
        }
    }

    @Test func serverAlertsAreShownByTheFrontend() async {
        await withWorld { world in
            let alert = ServerAlert(
                id: "alert",
                date: Date(timeIntervalSince1970: 1_700_000_000),
                url: URL(string: "http://127.0.0.1:9/alert")!,
                message: "Something happened",
                adminOnly: false,
                ios: .init(min: nil, max: nil),
                core: .init(min: nil, max: nil)
            )
            world.coordinator.show(alert: alert)
            #expect(world.frontend.shownAlerts == [alert])
        }
    }

    @Test func aNewWindowOpensThePageItWasAskedForWith() async {
        await withWorld(serverCount: 2) { world in
            let page = NewWindowPage(serverId: world.servers.all[0].identifier.rawValue, path: "/energy")
            world.coordinator.onOpenServer = { _ in }

            world.coordinator.openPage(of: page.activity)

            let hasOpened = await waitUntil { !world.frontend.openedInlineURLs.isEmpty }
            #expect(hasOpened)
            #expect(world.frontend.openedInlineURLs.map(\.path) == ["/energy"])
        }
    }

    /// What is presented in the windows that were already open stays.
    @Test func aNewWindowLeavesTheOtherWindowsAsTheyAre() async {
        await withWorld { world in
            var dismissals = 0
            let listener = AppPresentationDismisser.shared.dismissAllPublisher.sink { dismissals += 1 }
            defer { listener.cancel() }
            world.coordinator.onOpenServer = { _ in }

            world.coordinator.openPage(of: NewWindowPage(
                serverId: world.servers.all[0].identifier.rawValue,
                path: "/energy"
            ).activity)

            let hasOpened = await waitUntil { !world.frontend.openedInlineURLs.isEmpty }
            #expect(hasOpened)
            #expect(dismissals == 0)
        }
    }

    /// The page can be asked for before the window's view appears: it is opened once it does.
    @Test func aPageAskedForBeforeTheWindowIsUpWaitsForIt() async {
        await withWorld { world in
            world.coordinator.openPage(of: NewWindowPage(
                serverId: world.servers.all[0].identifier.rawValue,
                path: "/energy"
            ).activity)
            try? await Task.sleep(nanoseconds: 100_000_000)
            #expect(world.frontend.openedInlineURLs.isEmpty)

            let state = OnboardingStateObservable()
            let viewModel = ContainerViewModel()
            for _ in 1 ... 2 {
                world.coordinator.bind(state: state, viewModel: viewModel, appSettings: world.presenter)
            }

            let hasOpened = await waitUntil { !world.frontend.openedInlineURLs.isEmpty }
            #expect(hasOpened)
            try? await Task.sleep(nanoseconds: 100_000_000)
            #expect(world.frontend.openedInlineURLs.map(\.path) == ["/energy"])
        }
    }

    @Test func aNewWindowOfAnotherServerSwitchesToItFirst() async {
        await withWorld(serverCount: 2) { world in
            let other = MockWebFrontend(server: world.servers.all[1], presentationWindow: world.window)
            var switched: [Server] = []
            world.coordinator.onOpenServer = { server in
                switched.append(server)
                world.coordinator.setFrontend(other)
            }

            world.coordinator.openPage(of: NewWindowPage(
                serverId: other.server.identifier.rawValue,
                path: "/energy"
            ).activity)

            let hasOpened = await waitUntil { !other.openedInlineURLs.isEmpty }
            #expect(hasOpened)
            #expect(switched.map(\.identifier) == [other.server.identifier])
            #expect(other.openedInlineURLs.map(\.path) == ["/energy"])
            #expect(world.frontend.openedInlineURLs.isEmpty)
        }
    }

    @Test func aWindowWithoutAPageOrOfAnUnknownServerStaysAsItIs() async {
        await withWorld { world in
            world.coordinator.onOpenServer = { _ in }
            world.coordinator.openPage(of: SceneActivity.webView.activity(with: [:]))
            world.coordinator.openPage(of: NewWindowPage(serverId: "gone", path: "/energy").activity)

            try? await Task.sleep(nanoseconds: 100_000_000)
            #expect(world.frontend.openedInlineURLs.isEmpty)
        }
    }
}
