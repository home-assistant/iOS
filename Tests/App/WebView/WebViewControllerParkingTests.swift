@testable import HomeAssistant
@testable import Shared
import UIKit
import WebKit
import XCTest

/// The controller parks the web view while no window of the app is visible.
@MainActor
final class WebViewControllerParkingTests: XCTestCase {
    private var previousCachedApis: [Identifier<Server>: HomeAssistantAPI]!
    private var isWindowVisible = true
    private var scheduledActions: [@MainActor () -> Void] = []
    private var cancelledTimers = 0
    private var previousIsCatalyst = false

    override func setUp() {
        super.setUp()
        previousCachedApis = Current.cachedApis
        previousIsCatalyst = Current.isCatalyst
    }

    override func tearDown() {
        // A cached API left behind stays registered with the app's sensor container.
        Current.cachedApis = previousCachedApis
        previousCachedApis = nil
        Current.isCatalyst = previousIsCatalyst
        isWindowVisible = true
        scheduledActions = []
        cancelledTimers = 0
        super.tearDown()
    }

    func testAFrontendIsParkedOnceNoWindowHasBeenVisibleForTheDelay() throws {
        let sut = makeSUT()
        isWindowVisible = false

        sut.updateFrontendParking()
        XCTAssertFalse(sut.webViewParking.isParked, "switching to another app for a moment parks nothing")

        try parkAfterTheDelay()

        XCTAssertTrue(sut.webViewParking.isParked)
        XCTAssertNil(sut.webView.superview)
        XCTAssertFalse(sut.isFrontendOnScreen)
    }

    func testAWindowThatIsBackBeforeTheDelayLeavesTheFrontendAlone() {
        let sut = makeSUT()
        isWindowVisible = false
        sut.updateFrontendParking()

        isWindowVisible = true
        sut.updateFrontendParking()

        XCTAssertEqual(cancelledTimers, 1)
        XCTAssertFalse(sut.webViewParking.isParked)
        XCTAssertTrue(sut.isFrontendOnScreen)
    }

    /// The notification about a window that is back and the timer can cross.
    func testATimerThatFiresWithAWindowVisibleParksNothing() throws {
        let sut = makeSUT()
        isWindowVisible = false
        sut.updateFrontendParking()
        isWindowVisible = true

        try XCTUnwrap(scheduledActions.first)()

        XCTAssertFalse(sut.webViewParking.isParked)
        XCTAssertTrue(sut.webView.superview === sut.view)
    }

    func testARetiredFrontendIsNotParked() throws {
        let sut = makeSUT()
        isWindowVisible = false
        sut.updateFrontendParking()

        sut.retireFrontend()
        try XCTUnwrap(scheduledActions.first)()
        sut.updateFrontendParking()

        XCTAssertFalse(sut.webViewParking.isParked)
        XCTAssertEqual(scheduledActions.count, 1)
    }

    func testOffTheMacNothingIsParked() {
        let sut = makeSUT()
        sut.isAnyAppWindowVisible = nil

        sut.updateFrontendParking()
        sut.parkFrontendIfOutOfSight()

        XCTAssertTrue(scheduledActions.isEmpty)
        XCTAssertFalse(sut.webViewParking.isParked)
        XCTAssertTrue(sut.webView.superview === sut.view)
    }

    #if !targetEnvironment(macCatalyst)
    func testOffTheMacThereIsNoWindowVisibility() {
        XCTAssertNil(WebViewController(server: .fake()).isAnyAppWindowVisible)
    }
    #endif

    /// Parking only happens on the Mac, where the web view sits below the status bar view.
    func testAVisibleWindowPutsTheFrontendBackWithItsLayout() throws {
        Current.isCatalyst = true
        let sut = makeSUT()
        let statusBarView = UIView()
        sut.view.addSubview(statusBarView)
        sut.statusBarView = statusBarView
        sut.setupWebViewConstraints(statusBarView: statusBarView)
        let anchor = AssistZoomAnchorView.install(in: sut.view, alignedTo: sut.webView)
        sut.assistZoomAnchorView = anchor
        isWindowVisible = false
        sut.updateFrontendParking()
        try parkAfterTheDelay()

        isWindowVisible = true
        sut.updateFrontendParking()

        XCTAssertFalse(sut.webViewParking.isParked)
        XCTAssertTrue(sut.webView.superview === sut.view)
        XCTAssertTrue(sut.isFrontendOnScreen)
        XCTAssertEqual(sut.webViewTopConstraint?.isActive, true)
        XCTAssertTrue(sut.webViewTopConstraint?.secondItem === statusBarView, "pinned below the status bar view")
        XCTAssertFalse(statusBarView.isHidden)
        let pinnedEdges = sut.view.constraints.filter { $0.firstItem === sut.webView && $0.isActive }
        XCTAssertEqual(pinnedEdges.count, 4, "left, right, bottom and top went with the web view")
        XCTAssertNil(anchor.superview, "its constraints to the web view went with the web view")
        XCTAssertTrue(sut.assistZoomAnchorView?.superview === sut.view)
    }

    /// A hidden page drops its connection after five minutes, and the empty state waits for a window.
    func testTheDisconnectedEmptyStateWaitsForAVisibleWindow() throws {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        isWindowVisible = false
        sut.updateFrontendParking()
        try parkAfterTheDelay()
        XCTAssertTrue(sut.didEnterBackgroundSinceLastActivation)
        sut.connectionState = .disconnected

        sut.showEmptyState()

        XCTAssertNil(overlayState.emptyState)
        XCTAssertTrue(sut.isEmptyStateDeferredUntilActive)

        isWindowVisible = true
        sut.updateFrontendParking()
        defer { sut.emptyStateTimer?.invalidate() }

        XCTAssertFalse(sut.isEmptyStateDeferredUntilActive)
        XCTAssertFalse(sut.didEnterBackgroundSinceLastActivation)
        XCTAssertNil(overlayState.emptyState)
        XCTAssertNotNil(sut.emptyStateTimer)
    }

    /// A showing empty state would keep reconnecting into the window nobody can see.
    func testParkingTakesDownADisconnectedEmptyStateUntilAWindowIsBack() throws {
        let sut = makeSUT()
        let overlayState = WebFrontendOverlayState()
        sut.overlayState = overlayState
        sut.connectionState = .disconnected
        sut.showEmptyState()
        XCTAssertNotNil(overlayState.emptyState)

        isWindowVisible = false
        sut.updateFrontendParking()
        try parkAfterTheDelay()

        XCTAssertNil(overlayState.emptyState)
        XCTAssertTrue(sut.isEmptyStateDeferredUntilActive)

        isWindowVisible = true
        sut.updateFrontendParking()
        defer { sut.emptyStateTimer?.invalidate() }

        XCTAssertFalse(sut.isEmptyStateDeferredUntilActive)
        XCTAssertNotNil(sut.emptyStateTimer)
    }

    /// A scene that activates while its window is covered leaves the grace period to unparking.
    func testASceneThatActivatesWhileTheFrontendIsParkedStartsNoGracePeriod() throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first)
        let sut = makeSUT()
        sut.overlayState = WebFrontendOverlayState()
        isWindowVisible = false
        sut.updateFrontendParking()
        try parkAfterTheDelay()
        sut.connectionState = .disconnected
        sut.showEmptyState()

        sut.sceneDidActivate(Notification(name: UIScene.didActivateNotification, object: scene))

        XCTAssertTrue(sut.isEmptyStateDeferredUntilActive)
        XCTAssertNil(sut.emptyStateTimer)
    }

    /// Hiding the app parks the frontend as well, and there the scene reports its own return.
    func testASceneThatIsNotActiveYetIsLeftToReportItsOwnActivation() throws {
        let sut = makeSUT()
        isWindowVisible = false
        sut.updateFrontendParking()
        try parkAfterTheDelay()
        sut.isSceneActive = { _ in false }

        isWindowVisible = true
        sut.updateFrontendParking()

        XCTAssertFalse(sut.webViewParking.isParked)
        XCTAssertTrue(sut.didEnterBackgroundSinceLastActivation)
    }

    private func parkAfterTheDelay() throws {
        try XCTUnwrap(scheduledActions.last)()
    }

    private func makeSUT() -> WebViewController {
        let sut = WebViewController(server: .fake())
        sut.isSceneActive = { _ in true }
        sut.isAppInBackground = { false }
        sut.isAnyAppWindowVisible = { [unowned self] in isWindowVisible }
        sut.webViewParking = WebViewParking(
            delay: 30,
            scheduleTimer: { [unowned self] _, action in
                scheduledActions.append(action)
                return { [unowned self] in cancelledTimers += 1 }
            }
        )
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
        // KVC-setting the view bypasses loadView/viewDidLoad, so the web view is provided explicitly.
        sut.setValue(containerView, forKey: "view")
        let webView = WKWebView(frame: containerView.bounds)
        containerView.addSubview(webView)
        sut.webView = webView
        return sut
    }
}
