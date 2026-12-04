import Foundation
@testable import HomeAssistant
import Shared
import UIKit
import XCTest

final class MockWebViewController: WebViewControllerProtocol, WebFrontend {
    var webViewExternalMessageHandler: WebViewExternalMessageHandlerProtocol
    var canGoBack: Bool = false
    var canGoForward: Bool = false
    var currentPageURL: URL?
    var traitCollection: UITraitCollection = .init()
    var server: Server = ServerFixture.standard
    var connectionState: FrontEndConnectionState = .connected
    var overlayedController: UIViewController?
    lazy var cameraOverlayPresenter = CameraOverlayPresenter(kiosk: nil)
    var unrelatedDashboardModal: UIViewController?
    var dashboardModal: UIViewController? { unrelatedDashboardModal ?? overlayedController }
    var defersDashboardCameraReplacement = false
    private(set) var finishDashboardCameraReplacement: (() -> Void)?
    var assistZoomAnchorView: UIView?
    var pendingAssistZoomSourceView: UIView?
    var presentsNextAssistAsSheet = false

    var presentOverlayControllerCalled = false
    var presentControllerCalled = false
    var evaluateJavaScriptCalled = false
    var evaluateJavaScriptCallCount = 0
    var lastEvaluatedJavaScriptScript: String?
    var lastEvaluatedJavaScriptCompletion: ((Any?, (any Error)?) -> Void)?
    var evaluateJavaScriptExpectation: XCTestExpectation?
    var dismissControllerAboveOverlayControllerCalled = false
    var dismissOverlayControllerCalled = false
    var dismissOverlayControllerLastAnimated = false
    var dismissOverlayControllerLastCompletion: (() -> Void)?
    var updateSettingsButtonCalled = false
    var lastSettingButtonState: String?
    var navigateToPathCalled = false
    var lastNavigateToPathPath: String?
    var updateImprovEntryViewCalled = false
    var lastUpdateImprovEntryViewState = false
    var refreshCalled = false
    var navigateToRootCalled = false
    var presentAlertControllerCalled = false
    var shownBannerRequests = [BannerRequest]()
    var hiddenBannerIDs = [String]()
    var onscreenEntityId: String?
    var handleExternalAuthFailureCalled = false
    var lastExternalAuthFailure: Error?
    var handleExternalAuthFailureExpectation: XCTestExpectation?
    var handleFrontendRestoredFromPageCacheCalled = false
    var showLoggedOutStateCalled = false
    var showLoggedOutStateExpectation: XCTestExpectation?
    var openInBrowserCalled = false
    var handleOverlayDismissedCallCount = 0

    init() {
        self.webViewExternalMessageHandler = MockWebViewExternalMessageHandler()
    }

    var presentationWindow: UIWindow?
    private(set) var showSettingsCalled = false

    func load(request: URLRequest) {
        // Simulate loading a request
    }

    func showSettingsViewController() {
        showSettingsCalled = true
    }

    func openDebug() {
        // Simulate opening debug view
    }

    private(set) var goBackCallCount = 0
    func goBack() {
        goBackCallCount += 1
    }

    private(set) var goForwardCallCount = 0
    func goForward() {
        goForwardCallCount += 1
    }

    func openInBrowser() {
        openInBrowserCalled = true
    }

    func styleUI() {
        // Simulate styling UI
    }

    func presentOverlayController(controller: UIViewController, animated: Bool) {
        presentOverlayControllerCalled = true
        overlayedController = controller
    }

    func presentDashboardCamera(
        _ controller: UIViewController,
        replacing previous: UIViewController?,
        shouldPresent: @escaping () -> Bool,
        onRejected: @escaping () -> Void
    ) {
        let show = { [weak self] in
            guard let self else { return }
            if unrelatedDashboardModal == nil, shouldPresent() {
                presentOverlayController(controller: controller, animated: true)
            } else {
                onRejected()
            }
        }
        if defersDashboardCameraReplacement, let previous, overlayedController === previous {
            finishDashboardCameraReplacement = { [weak self] in
                self?.finishDashboardCameraReplacement = nil
                self?.overlayedController = nil
                show()
            }
        } else {
            show()
        }
    }

    private(set) var makeWebViewFirstResponderCalled = false
    /// How many scripts had already run when the web view was made first responder.
    private(set) var scriptsRunBeforeMakingWebViewFirstResponder: Int?

    func makeWebViewFirstResponder() {
        makeWebViewFirstResponderCalled = true
        scriptsRunBeforeMakingWebViewFirstResponder = evaluateJavaScriptCallCount
    }

    func evaluateJavaScript(_ script: String, completion: ((Any?, (any Error)?) -> Void)?) {
        evaluateJavaScriptCalled = true
        evaluateJavaScriptCallCount += 1
        lastEvaluatedJavaScriptScript = script
        lastEvaluatedJavaScriptCompletion = completion
        evaluateJavaScriptExpectation?.fulfill()
    }

    func dismissOverlayController(animated: Bool, completion: (() -> Void)?) {
        dismissOverlayControllerCalled = true
        dismissOverlayControllerLastAnimated = animated
        dismissOverlayControllerLastCompletion = completion
    }

    func dismissControllerAboveOverlayController() {
        dismissControllerAboveOverlayControllerCalled = true
    }

    func updateFrontendConnectionState(state: String) {
        updateSettingsButtonCalled = true
        lastSettingButtonState = state
    }

    func handleFrontendRestoredFromPageCache() {
        handleFrontendRestoredFromPageCacheCalled = true
    }

    func handleExternalAuthFailure(error: Error) {
        handleExternalAuthFailureCalled = true
        lastExternalAuthFailure = error
        handleExternalAuthFailureExpectation?.fulfill()
    }

    func showLoggedOutState() {
        showLoggedOutStateCalled = true
        showLoggedOutStateExpectation?.fulfill()
    }

    func updateImprovEntryView(show: Bool) {
        updateImprovEntryViewCalled = true
        lastUpdateImprovEntryViewState = show
    }

    func navigateToPath(path: String) {
        navigateToPathCalled = true
        lastNavigateToPathPath = path
    }

    func showBanner(request: BannerRequest) {
        shownBannerRequests.append(request)
    }

    func hideBanner(id: String) {
        hiddenBannerIDs.append(id)
    }

    func refresh() {
        refreshCalled = true
    }

    func navigateToRoot() {
        navigateToRootCalled = true
    }

    func show(alert: ServerAlert) {}

    func open(inline url: URL, avoidUnnecessaryReload: Bool) {}

    func openPanel(_ url: URL) {}

    func handleOverlayDismissed() {
        handleOverlayDismissedCallCount += 1
    }

    func refreshIfDisconnected() {
        // Simulate conditional refresh
    }

    func presentAlertController(controller: UIViewController, animated: Bool) {
        presentAlertControllerCalled = true
    }

    func setOnscreenEntity(entityId: String) {
        onscreenEntityId = entityId
    }

    func clearOnscreenEntity(entityId: String) {
        guard onscreenEntityId == entityId else { return }
        onscreenEntityId = nil
    }
}
