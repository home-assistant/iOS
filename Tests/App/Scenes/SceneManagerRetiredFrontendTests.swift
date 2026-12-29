@testable import HomeAssistant
@testable import Shared
import UIKit
import XCTest

/// The scene manager hands out the frontend that registered last to every request without a window
/// behind it. Once that one retires, a frontend still on screen has to take its place.
@MainActor
final class SceneManagerRetiredFrontendTests: XCTestCase {
    private var sut: SceneManager!
    private var scene: UIWindowScene!
    private var windows: [UIWindow] = []
    /// Registered coordinators are held weakly, so the test keeps them.
    private var coordinators: [MockAppCoordinator] = []

    override func setUpWithError() throws {
        try super.setUpWithError()
        sut = SceneManager()
        scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
    }

    override func tearDown() {
        coordinators = []
        windows = []
        scene = nil
        sut = nil
        super.tearDown()
    }

    func testTheNewestFrontendInAnOpenWindowTakesOverFromARetiredOne() {
        let older = makeFrontend(inWindow: true)
        let newer = makeFrontend(inWindow: true)
        let closed = makeFrontend(inWindow: true)
        [older, newer, closed].forEach(sut.setWebViewController)

        closed.retireFrontend()

        XCTAssertIdentical(sut.webViewControllerPromise.value, newer)
    }

    func testAFrontendThatIsRetiredOrInNoWindowDoesNotTakeOver() {
        let open = makeFrontend(inWindow: true)
        let retired = makeFrontend(inWindow: true)
        let windowless = makeFrontend(inWindow: false)
        let closed = makeFrontend(inWindow: true)
        [open, retired, windowless, closed].forEach(sut.setWebViewController)

        retired.retireFrontend()
        XCTAssertIdentical(sut.webViewControllerPromise.value, closed, "it was not the app-wide one")

        closed.retireFrontend()
        XCTAssertIdentical(sut.webViewControllerPromise.value, open)
    }

    func testAFrontendWhoseSceneIsGoneDoesNotTakeOver() {
        let other = makeFrontend(inWindow: true)
        let closed = makeFrontend(inWindow: true)
        [other, closed].forEach(sut.setWebViewController)
        sut.isSceneConnected = { _ in false }

        closed.retireFrontend()

        XCTAssertIdentical(sut.webViewControllerPromise.value, closed)
    }

    /// Going back to a pending promise would run every request made in the meantime on the next window.
    func testTheRetiredFrontendStaysWhileNoOtherIsOnScreen() {
        let closed = makeFrontend(inWindow: true)
        sut.setWebViewController(closed)

        closed.retireFrontend()

        XCTAssertIdentical(sut.webViewControllerPromise.value, closed)
    }

    /// The App Labs native home has no web view: the last frontend there was is let go rather than kept
    /// for as long as the native home is on, and whoever asks for one waits for the next.
    func testARetiredFrontendThatNothingReplacesCanBeForgotten() {
        weak var closed: WebViewController?
        autoreleasepool {
            let controller = makeFrontend(inWindow: true)
            closed = controller
            sut.setWebViewController(controller)
            controller.retireFrontend()
            XCTAssertIdentical(sut.webViewControllerPromise.value, controller)
            windows = []
        }

        sut.forgetRetiredWebViewController()

        XCTAssertFalse(sut.webViewControllerPromise.isFulfilled)
        let deadline = Date().addingTimeInterval(30)
        while closed != nil, Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.01))
        }
        XCTAssertNil(closed)

        // The next frontend is the one handed out again.
        let next = makeFrontend(inWindow: true)
        sut.setWebViewController(next)
        XCTAssertIdentical(sut.webViewControllerPromise.value, next)
    }

    /// Whoever only presents over the frontend gets whichever is on screen.
    func testTheFrontendHandedOutIsTheWebViewUnlessTheAppsOwnPagesAreOnScreen() {
        let web = makeFrontend(inWindow: true)
        sut.setWebViewController(web)
        sut.registerAppCoordinator(makeCoordinator(for: web))

        let handedWeb = expectation(description: "the web view is handed out")
        sut.withFrontend { frontend in
            XCTAssertIdentical(frontend, web)
            handedWeb.fulfill()
        }
        wait(for: [handedWeb], timeout: 10)

        // The App Labs native home: its coordinator's frontend is the app's own pages.
        let native = NativeHomeFrontend(viewModel: NativeHomeViewModel(server: .fake()), showRoot: {})
        let coordinator = MockAppCoordinator()
        coordinator.frontend = native
        coordinators.append(coordinator)
        sut.registerAppCoordinator(coordinator)

        let handedNative = expectation(description: "the app's own pages are handed out")
        sut.withFrontend { frontend in
            XCTAssertIdentical(frontend, native)
            handedNative.fulfill()
        }
        wait(for: [handedNative], timeout: 10)
    }

    /// Asked for before either kind of frontend exists, as a notification tapped at launch asks: the
    /// request waits for whichever comes, the app's own pages included.
    func testARequestMadeBeforeAnyFrontendIsHandedTheFirstThatComes() {
        let native = NativeHomeFrontend(viewModel: NativeHomeViewModel(server: .fake()), showRoot: {})
        let handed = expectation(description: "the app's own pages are handed out")
        sut.withFrontend { frontend in
            XCTAssertIdentical(frontend, native)
            handed.fulfill()
        }

        sut.nativeFrontendDidStart(native)

        wait(for: [handed], timeout: 10)

        // A web view that comes later finds nobody waiting.
        sut.setWebViewController(makeFrontend(inWindow: true))
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
    }

    func testARequestMadeBeforeAnyFrontendIsHandedTheWebViewWhenThatComesFirst() {
        let web = makeFrontend(inWindow: true)
        let handed = expectation(description: "the web view is handed out")
        sut.withFrontend { frontend in
            XCTAssertIdentical(frontend, web)
            handed.fulfill()
        }

        sut.setWebViewController(web)

        wait(for: [handed], timeout: 10)
    }

    func testTheAppsOwnPagesKeepTrackOfWhatTheyPresented() {
        let native = NativeHomeFrontend(viewModel: NativeHomeViewModel(server: .fake()), showRoot: {})
        XCTAssertNil(native.overlayedController)

        var wentBackToRoot = 0
        let rooted = NativeHomeFrontend(viewModel: NativeHomeViewModel(server: .fake())) { wentBackToRoot += 1 }
        rooted.navigateToRoot()
        XCTAssertEqual(wentBackToRoot, 1)
        // The server's address with no page is the page the app opens on, not one that is missing.
        rooted.open(address: "/")
        rooted.openPanel(URL(string: "http://ha.local:8123")!)
        XCTAssertEqual(wentBackToRoot, 3)
        // Remembered from last time, it is where the app already is.
        rooted.restore(address: "/?external_auth=1")
        XCTAssertEqual(wentBackToRoot, 3)
        XCTAssertTrue(NativeHomeFrontend.isRoot(""))
        XCTAssertFalse(NativeHomeFrontend.isRoot("/home"))

        // With nothing presented there is nothing to dismiss, and whoever asked is told at once.
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIViewController()
        windows.append(window)
        native.window = window
        XCTAssertIdentical(native.presentationWindow, window)
        var dismissed = false
        native.dismissOverlayController(animated: false) { dismissed = true }
        XCTAssertTrue(dismissed)
        XCTAssertEqual(
            NativeHomeFrontend.address(of: URL(string: "http://ha.local:8123/lovelace/rooms?edit=1")!),
            "/lovelace/rooms?edit=1"
        )
        XCTAssertEqual(NativeHomeFrontend.address(of: URL(string: "http://ha.local:8123/home")!), "/home")
    }

    func testAFrontendStillInUseIsNotForgotten() {
        let open = makeFrontend(inWindow: true)
        sut.setWebViewController(open)

        sut.forgetRetiredWebViewController()

        XCTAssertIdentical(sut.webViewControllerPromise.value, open)
    }

    func testARetiredFrontendIsReleasedOnceAnotherTookOver() {
        sut.setWebViewController(makeFrontend(inWindow: true))
        weak var closed: WebViewController?
        autoreleasepool {
            let controller = makeFrontend(inWindow: true)
            closed = controller
            sut.setWebViewController(controller)
            controller.retireFrontend()
        }

        // UIKit holds a controller whose view just went into a window until the run loop has turned.
        let deadline = Date().addingTimeInterval(30)
        while closed != nil, Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.01))
        }
        XCTAssertNil(closed)
    }

    func testTheCoordinatorOfTheFrontendThatTakesOverBecomesTheAppWideOne() throws {
        let open = makeFrontend(inWindow: true)
        let closed = makeFrontend(inWindow: true)
        let openCoordinator = makeCoordinator(for: open)
        let closedCoordinator = makeCoordinator(for: closed)
        [openCoordinator, closedCoordinator].forEach(sut.registerAppCoordinator)
        [open, closed].forEach(sut.setWebViewController)

        closed.retireFrontend()

        XCTAssertIdentical(try XCTUnwrap(sut.appCoordinator.value), openCoordinator)
    }

    /// A window on onboarding has a coordinator and no frontend, and stays the app-wide one if it
    /// registered last.
    func testACoordinatorThatIsNotTheRetiredFrontendsStaysTheAppWideOne() throws {
        let open = makeFrontend(inWindow: true)
        let closed = makeFrontend(inWindow: true)
        let onboardingCoordinator = MockAppCoordinator()
        [makeCoordinator(for: open), makeCoordinator(for: closed), onboardingCoordinator]
            .forEach(sut.registerAppCoordinator)
        [open, closed].forEach(sut.setWebViewController)

        closed.retireFrontend()

        XCTAssertIdentical(try XCTUnwrap(sut.appCoordinator.value), onboardingCoordinator)
        XCTAssertIdentical(sut.webViewControllerPromise.value, open)
    }

    func testPreferredWebViewControllerPrefersKeyActiveThenForegroundThenLive() {
        XCTAssertNil(sut.preferredWebViewController)

        let windowless = makeFrontend(inWindow: false)
        let windowlessCoordinator = makeCoordinator(for: windowless)
        sut.registerAppCoordinator(windowlessCoordinator)
        XCTAssertIdentical(sut.preferredWebViewController, windowless)

        let foreground = makeFrontend(inWindow: true)
        let foregroundCoordinator = makeCoordinator(for: foreground)
        sut.registerAppCoordinator(foregroundCoordinator)
        // `foreground` is attached to an active/foreground UIWindowScene, beating the windowless controller.
        XCTAssertIdentical(sut.preferredWebViewController, foreground)

        let keyFrontend = makeFrontend(inWindow: true)
        keyFrontend.presentationWindow?.makeKeyAndVisible()
        let keyCoordinator = makeCoordinator(for: keyFrontend)
        sut.registerAppCoordinator(keyCoordinator)
        // Duplicate coordinator pointing at the same controller is deduplicated.
        let duplicateCoordinator = makeCoordinator(for: keyFrontend)
        sut.registerAppCoordinator(duplicateCoordinator)
        XCTAssertIdentical(sut.preferredWebViewController, keyFrontend)
        XCTAssertEqual(sut.activeWebViewControllers.count, 3)

        keyFrontend.retireFrontend()
        XCTAssertIdentical(sut.preferredWebViewController, foreground)
    }

    private func makeCoordinator(for frontend: WebViewController) -> MockAppCoordinator {
        let coordinator = MockAppCoordinator()
        coordinator.frontend = frontend
        coordinators.append(coordinator)
        return coordinator
    }

    private func makeFrontend(inWindow: Bool) -> WebViewController {
        let controller = WebViewController(server: .fake())
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
        // KVC-setting the view bypasses loadView/viewDidLoad, which would build a real web view.
        controller.setValue(view, forKey: "view")
        if inWindow {
            let window = UIWindow(windowScene: scene)
            window.addSubview(view)
            windows.append(window)
        }
        return controller
    }
}
