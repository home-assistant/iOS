@testable import HomeAssistant
@testable import Shared
import UIKit
import WebKit
import XCTest

/// SwiftUI dismantles a `FrontendView`'s controller on a reset, on a server switch and when its window
/// goes, and the view model drops the tab bar's. What still references the controller afterwards must
/// not keep its frontend running.
@MainActor
final class WebViewControllerRetirementTests: XCTestCase {
    private var previousWebsiteDataStoreHandler: WebsiteDataStoreHandlerProtocol!
    private var websiteDataStoreHandler: CountingWebsiteDataStoreHandler!

    override func setUp() {
        super.setUp()
        previousWebsiteDataStoreHandler = Current.websiteDataStoreHandler
        websiteDataStoreHandler = CountingWebsiteDataStoreHandler()
        Current.websiteDataStoreHandler = websiteDataStoreHandler
    }

    override func tearDown() {
        Current.websiteDataStoreHandler = previousWebsiteDataStoreHandler
        websiteDataStoreHandler = nil
        super.tearDown()
    }

    func testDismantlingAFrontendViewRetiresItsController() {
        let controller = FrontendView(server: .fake(), overlayState: WebFrontendOverlayState())
            .makeWebViewController()

        FrontendView.dismantleUIViewController(controller, coordinator: ())

        XCTAssertTrue(controller.isRetired)
    }

    /// The tab bar's slot hosts a controller the view model built itself, so the view model is the only
    /// one who can retire it when it drops it.
    func testResettingTheFrontendRetiresTheControllerItDrops() {
        let viewModel = HomeAssistantViewModel(server: .fake())
        let controller = makeSUT()
        viewModel.handleWebViewController(controller)

        viewModel.resetWebFrontend()

        XCTAssertTrue(controller.isRetired)
        XCTAssertNil(viewModel.webViewController)
    }

    /// A server switch or a closing window drops the view model without a reset, and with the tab bar
    /// on no `FrontendView` is there to dismantle the controller it still holds.
    func testDroppingTheViewModelRetiresTheControllerItStillHolds() {
        let controller = makeSUT()
        weak var droppedModel: HomeAssistantViewModel?
        autoreleasepool {
            let viewModel = HomeAssistantViewModel(server: .fake())
            droppedModel = viewModel
            viewModel.handleWebViewController(controller)
        }

        XCTAssertNil(droppedModel, "the standby-loader tasks must not hold the model past its owner")
        XCTAssertTrue(controller.isRetired)
    }

    /// Deep links, the kiosk dashboard and a reload after a server version change all go through
    /// `load(request:)` or `reload()`, so a retired controller refuses there rather than in each of them.
    func testRetiringTakesThePageDownAndKeepsItDown() throws {
        let (sut, webView) = makeSUTWithRecordingWebView()
        let serverURL = try XCTUnwrap(URL(string: "https://example.com/lovelace/0"))

        sut.retireFrontend()
        XCTAssertEqual(webView.loadedURLs, [WebViewController.blankPageURLString])

        sut.load(request: URLRequest(url: serverURL))
        sut.reload()
        sut.goBack()
        sut.goForward()
        sut.retireFrontend()

        XCTAssertEqual(webView.loadedURLs, [WebViewController.blankPageURLString])
        XCTAssertEqual(webView.reloadCount, 0)
        XCTAssertEqual(webView.historyMoves, 0, "the blank page keeps the frontend in the history")
    }

    /// The last load of this address failed over a certificate, so the app becoming active or a server update
    /// waits for the user instead of putting the loader back over the screen asking them to act.
    func testALoadOfAnAddressThatFailedOverACertificateWaits() async throws {
        let (sut, webView) = makeSUTWithRecordingWebView()
        let webviewURL = await sut.server.webviewURL()
        let url = try XCTUnwrap(webviewURL)
        sut.latestLoadError = UntrustedServerCertificateFixture.makeError(failingURL: url)
        sut.untrustedServerTrust = UntrustedServerCertificateFixture.makeTrust()

        sut.loadActiveURLIfNeeded()
        await sut.loadActiveURLTask?.value

        XCTAssertEqual(webView.loadedURLs, [])
    }

    /// A client certificate imported elsewhere (the Settings window, say) may have fixed it, so the load goes
    /// ahead.
    func testALoadWaitingOnACertificateGoesAheadOnceTheCertificatesChanged() async throws {
        let (sut, webView) = makeSUTWithRecordingWebView()
        let webviewURL = await sut.server.webviewURL()
        let url = try XCTUnwrap(webviewURL)
        sut.latestLoadError = URLError(.clientCertificateRequired, userInfo: [NSURLErrorFailingURLErrorKey: url])
        sut.clientCertificateIssue = .required
        sut.server.update { $0.connection.clientCertificate = ClientCertificate(
            keychainIdentifier: "id",
            displayName: "Test"
        ) }

        sut.loadActiveURLIfNeeded()
        await sut.loadActiveURLTask?.value

        XCTAssertEqual(webView.loadedURLs.count, 1)
    }

    // MARK: - Kiosk auto-reload

    func testKioskAutoReloadReloadsALoadedFrontend() async {
        let (sut, webView) = makeSUTWithRecordingWebView()
        sut.connectionState = .loaded

        sut.applyAutoReload(.minutes10)
        sut.autoReloadTimer?.fire()
        for _ in 0 ..< 3000 where webView.reloadCount == 0 {
            try? await Task.sleep(for: .milliseconds(10))
        }

        XCTAssertEqual(webView.reloadCount, 1)
        sut.applyAutoReload(.never)
        XCTAssertNil(sut.autoReloadTimer)
    }

    func testKioskAutoReloadRecoversADisconnectedFrontendShowingTheEmptyState() {
        let (sut, _) = makeSUTWithRecordingWebView()
        var recovered = false
        sut.resetFrontendAction = { recovered = true }
        sut.overlayState = WebFrontendOverlayState()
        sut.connectionState = .disconnected
        sut.showEmptyState()

        sut.performKioskAutoReload()

        XCTAssertTrue(recovered)
    }

    /// Reloading can't fix a refused session, and a certificate problem fails every reload the same way.
    func testKioskAutoReloadLeavesRefusedSessionsAndCertificateProblemsAlone() {
        let (sut, webView) = makeSUTWithRecordingWebView()
        sut.connectionState = .authInvalid
        sut.performKioskAutoReload()

        sut.connectionState = .loaded
        sut.clientCertificateIssue = .required
        sut.performKioskAutoReload()

        XCTAssertEqual(webView.reloadCount, 0)
    }

    /// The connection and activation notifications reach every controller alive, retired ones included.
    func testARetiredControllerDoesNotLoadTheActiveURL() {
        let sut = makeSUT()
        sut.retireFrontend()

        sut.loadActiveURLIfNeeded()

        XCTAssertEqual(websiteDataStoreHandler.cleanFrontendAssetCacheIfNeededCallCount, 0)
        XCTAssertNil(sut.loadActiveURLTask)
    }

    /// The cache check before a load is asynchronous, so a retirement can land while it is pending.
    func testRetiringWhileTheCacheCheckIsPendingStartsNoLoad() {
        let sut = makeSUT()
        websiteDataStoreHandler.holdsCompletions = true
        sut.loadActiveURLIfNeeded()
        XCTAssertEqual(websiteDataStoreHandler.cleanFrontendAssetCacheIfNeededCallCount, 1)

        sut.retireFrontend()
        websiteDataStoreHandler.completeHeldCacheChecks()

        XCTAssertNil(sut.loadActiveURLTask)
    }

    /// An attempt already running re-checks cancellation after every await, so cancelling it is what
    /// keeps it from evaluating the frontend's reload script or navigating once it wakes up.
    func testRetiringCancelsAnActiveURLAttemptInFlight() {
        let sut = makeSUT()
        let inFlight = Task<Void, Never> { _ = try? await Task.sleep(nanoseconds: 60 * 1_000_000_000) }
        sut.loadActiveURLTask = inFlight
        sut.loadActiveURLTaskStartDate = Current.date()

        sut.retireFrontend()

        XCTAssertTrue(inFlight.isCancelled)
        XCTAssertNil(sut.loadActiveURLTask)
    }

    /// A publish still resolving its entity holds the activity and would make it current when it lands.
    func testRetiringCancelsAnOnscreenContentPublishInFlight() {
        let sut = makeSUT()
        let inFlight = Task<Void, Never> { _ = try? await Task.sleep(nanoseconds: 60 * 1_000_000_000) }
        sut.onscreenContentTask = inFlight

        sut.retireFrontend()

        XCTAssertTrue(inFlight.isCancelled)
    }

    /// The overlay state and reconnect manager are the view model's, shared with the replacement
    /// controller, and the blank page's title would make the user activity current over the
    /// replacement's.
    func testRetiringLetsGoOfWhatItSharesWithItsReplacement() {
        let sut = makeSUT()
        sut.overlayState = WebFrontendOverlayState()
        sut.reconnectManager = WebViewReconnectManager()

        sut.retireFrontend()

        XCTAssertNil(sut.overlayState)
        XCTAssertNil(sut.reconnectManager)
        XCTAssertNil(sut.userActivity)
    }

    /// The model that wired them is what they reach, and a retired controller can outlive it by a long
    /// way: on the Mac the scene manager and SwiftUI both hold on to a closed window's controller.
    func testRetiringLetsGoOfTheCallbacksIntoItsOwner() {
        let sut = makeSUT()
        weak var droppedOwner: NSObject?
        autoreleasepool {
            let owner = NSObject()
            droppedOwner = owner
            sut.resetFrontendAction = { _ = owner }
            sut.onWebViewLoaded = { _ in _ = owner }
            sut.onPresentedPathChange = { _ in _ = owner }
        }

        sut.retireFrontend()

        XCTAssertNil(droppedOwner)
        XCTAssertNil(sut.resetFrontendAction)
        XCTAssertNil(sut.onWebViewLoaded)
        XCTAssertNil(sut.onPresentedPathChange)
    }

    /// The reconnect manager belongs to the model and can still hold the retired controller's recovery,
    /// which would otherwise reload a page that must stay down.
    func testARetiredControllerRecoversNothing() {
        let (sut, webView) = makeSUTWithRecordingWebView()
        var resetCount = 0
        sut.resetFrontendAction = { resetCount += 1 }
        sut.retireFrontend()

        sut.recoverDisconnectedFrontend()

        XCTAssertEqual(resetCount, 0)
        XCTAssertEqual(webView.loadedURLs, [WebViewController.blankPageURLString])
        XCTAssertEqual(webView.reloadCount, 0)
    }

    /// Resetting the frontend retires this controller from inside its own reset action.
    func testRetiringFromInsideTheResetActionIsSafe() {
        let sut = makeSUT()
        var resetCount = 0
        sut.resetFrontendAction = { [weak sut] in
            resetCount += 1
            sut?.retireFrontend()
        }

        sut.recoverDisconnectedFrontend()

        XCTAssertEqual(resetCount, 1)
        XCTAssertTrue(sut.isRetired)
    }

    /// The scene manager can hold a retired controller for as long as no other window takes its place.
    func testRetiringStopsTheKioskAutoReload() {
        let sut = makeSUT()
        sut.applyAutoReload(.minutes10)

        sut.retireFrontend()

        XCTAssertNil(sut.autoReloadTimer)
    }

    /// Closing a Mac window discards its scene session. SwiftUI only dismantles the controller of a closed
    /// window once the next one closes, and opening the app again builds a new one in a new session.
    func testDiscardingTheSceneSessionOfAFrontendRetiresIt() {
        let sut = makeSUT()
        sut.observeConnectionNotifications()
        sut.frontendSceneSessionIdentifier = "closed-window"

        WebViewController.noteDiscardedSceneSessions(withIdentifiers: ["some-other-window", "closed-window"])

        XCTAssertTrue(sut.isRetired)
    }

    func testDiscardingAnotherSceneSessionLeavesAFrontendRunning() {
        let sut = makeSUT()
        sut.observeConnectionNotifications()
        sut.frontendSceneSessionIdentifier = "open-window"

        WebViewController.noteDiscardedSceneSessions(withIdentifiers: ["closed-window"])

        XCTAssertFalse(sut.isRetired)
    }

    /// A frontend that was never in a window has no session to lose.
    func testDiscardingSceneSessionsLeavesAFrontendThatWasNeverShownRunning() {
        let sut = makeSUT()
        sut.observeConnectionNotifications()

        WebViewController.noteDiscardedSceneSessions(withIdentifiers: ["closed-window"])

        XCTAssertNil(sut.frontendSceneSessionIdentifier)
        XCTAssertFalse(sut.isRetired)
    }

    /// The session has to be remembered while the view is in a window: once the scene lets go of its
    /// windows, the frontend can no longer tell which session it was shown in.
    func testAFrontendRemembersTheSceneSessionItIsShownIn() throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let sut = makeSUT()
        let window = UIWindow(windowScene: scene)
        window.addSubview(sut.view)

        sut.rememberFrontendSceneSession()
        sut.view.removeFromSuperview()
        sut.rememberFrontendSceneSession()

        XCTAssertEqual(sut.frontendSceneSessionIdentifier, scene.session.persistentIdentifier)
    }

    /// The system reports discarded scene sessions to the app delegate, and the frontends hear of them
    /// from there.
    func testTheAppDelegatePassesDiscardedSceneSessionsOnToTheFrontends() throws {
        let appDelegate = try XCTUnwrap(AppDelegate.shared)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let sut = makeSUT()
        sut.observeConnectionNotifications()
        sut.frontendSceneSessionIdentifier = scene.session.persistentIdentifier

        appDelegate.application(UIApplication.shared, didDiscardSceneSessions: [scene.session])

        XCTAssertTrue(sut.isRetired)
    }

    private func makeSUT() -> WebViewController {
        makeSUTWithRecordingWebView().controller
    }

    private func makeSUTWithRecordingWebView() -> (controller: WebViewController, webView: RecordingWebView) {
        let sut = WebViewController(server: .fake())
        sut.isSceneActive = { _ in true }
        sut.isAppInBackground = { false }
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
        // KVC-setting the view bypasses loadView/viewDidLoad, so the web view is provided explicitly.
        sut.setValue(containerView, forKey: "view")
        let webView = RecordingWebView(frame: containerView.bounds)
        sut.webView = webView
        return (sut, webView)
    }
}

/// Records what it is asked to load instead of loading it, so a refused load is a fact rather than a
/// page that happened not to arrive in time.
private final class RecordingWebView: WKWebView {
    private(set) var loadedURLs = [String]()
    private(set) var reloadCount = 0
    private(set) var historyMoves = 0

    override func load(_ request: URLRequest) -> WKNavigation? {
        loadedURLs.append(request.url?.absoluteString ?? "nil")
        return nil
    }

    override func reload() -> WKNavigation? {
        reloadCount += 1
        return nil
    }

    override func goBack() -> WKNavigation? {
        historyMoves += 1
        return nil
    }

    override func goForward() -> WKNavigation? {
        historyMoves += 1
        return nil
    }
}

private final class CountingWebsiteDataStoreHandler: WebsiteDataStoreHandlerProtocol {
    private(set) var cleanFrontendAssetCacheIfNeededCallCount = 0
    /// Keeps the cache check pending until `completeHeldCacheChecks()`, the way the real one is
    /// asynchronous.
    var holdsCompletions = false
    private var heldCompletions = [(Bool) -> Void]()

    func cleanCache(dataTypes: Set<String>, completion: (() -> Void)?) {
        completion?()
    }

    func cleanFrontendAssetCacheIfNeeded(completion: ((Bool) -> Void)?) {
        cleanFrontendAssetCacheIfNeededCallCount += 1
        if holdsCompletions, let completion {
            heldCompletions.append(completion)
        } else {
            completion?(false)
        }
    }

    func completeHeldCacheChecks() {
        let completions = heldCompletions
        heldCompletions = []
        completions.forEach { $0(false) }
    }
}
