@testable import HomeAssistant
import PromiseKit
import Shared
import UIKit

/// Test double for `AppCoordinator`, recording the presentation calls the web frontend routes through it.
final class MockAppCoordinator: AppCoordinator {
    private(set) var showSettingsCalled = false
    private(set) var showAssistSettingsCalled = false
    private(set) var dismissPresentedContentCallCount = 0
    private(set) var activatedServers: [Server] = []
    private(set) var openedServers: [Server] = []
    private(set) var openedDeeplinks: [(server: Server, urlString: String)] = []
    private(set) var openedDeeplinksSelectingServer: [String] = []
    private(set) var selectServerCallCount = 0
    private(set) var setupCallCount = 0
    private(set) var selectServerZoomedFromStandBy = false
    private(set) var presentedViewControllers: [UIViewController] = []
    private(set) var shownAlerts: [ServerAlert] = []
    var onPresent: ((UIViewController) -> Void)?
    var onOpenDeeplink: ((String) -> Void)?
    var onSelectServer: (() -> Void)?
    var onShowSettings: (() -> Void)?
    var onShowAssistSettings: (() -> Void)?
    var onOpenServer: (() -> Void)?
    var onActivateServer: (() -> Void)?
    var completesPresentedContentDismissal = true

    var presentedViewController: UIViewController?
    var window: UIWindow?
    var frontend: (any WebFrontend)?

    func present(_ viewController: UIViewController, animated: Bool, completion: (() -> Void)?) {
        presentedViewControllers.append(viewController)
        completion?()
        onPresent?(viewController)
    }

    private(set) var presentedAlerts: [AppAlert] = []
    func present(alert: AppAlert) {
        presentedAlerts.append(alert)
        present(alert.makeAlertController(), animated: true, completion: nil)
    }

    func show(alert: ServerAlert) {
        shownAlerts.append(alert)
    }

    func showSettings() {
        showSettingsCalled = true
        onShowSettings?()
    }

    func showAssistSettings() {
        showAssistSettingsCalled = true
        onShowAssistSettings?()
    }

    private(set) var shownDownloadManagers: [DownloadManagerViewModel] = []
    func showDownloadManager(_ viewModel: DownloadManagerViewModel) {
        shownDownloadManagers.append(viewModel)
    }

    func showOnboardingPermissions(server: Server, steps: [OnboardingPermissionsNavigationViewModel.StepID]) {}

    func open(server: Server) -> Guarantee<any WebFrontend> {
        openedServers.append(server)
        onOpenServer?()
        return Guarantee<any WebFrontend> { _ in }
    }

    func activate(server: Server) {
        activatedServers.append(server)
        onActivateServer?()
    }

    func selectServer(prompt: ServerSelectPrompt?, zoomsFromStandBy: Bool, completion: @escaping (Server) -> Void) {
        selectServerCallCount += 1
        selectServerZoomedFromStandBy = zoomsFromStandBy
        onSelectServer?()
    }

    func presentInvitation(url: URL?) {}
    func setup() {
        setupCallCount += 1
    }

    func open(
        from: OpenSource,
        server: Server,
        urlString: String,
        skipConfirm: Bool,
        avoidUnnecessaryReload: Bool,
        isComingFromAppIntent: Bool
    ) {
        openedDeeplinks.append((server, urlString))
        onOpenDeeplink?(urlString)
    }

    func openSelectingServer(
        from: OpenSource,
        urlString: String,
        skipConfirm: Bool,
        queryParameters: [URLQueryItem]?,
        isComingFromAppIntent: Bool
    ) {
        openedDeeplinksSelectingServer.append(urlString)
    }

    func dismissPresentedContent(completion: (() -> Void)?) {
        dismissPresentedContentCallCount += 1
        if completesPresentedContentDismissal {
            completion?()
        }
    }
}
