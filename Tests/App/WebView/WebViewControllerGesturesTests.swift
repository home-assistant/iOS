@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit
import UIKit.UIGestureRecognizerSubclass
import WebKit

/// Swipes over the frontend run the action the user picked for them, once the swipe has ended.
///
/// `.sharedState`: the actions are read from the app-wide gesture preferences, and Settings opens
/// through the app's scene manager.
@Suite(.sharedState)
@MainActor
struct WebViewControllerGesturesTests {
    private func makeSUT() -> WebViewController {
        // A closed loopback port: the configuration Settings asks for never reaches a real instance.
        let sut = WebViewController(server: .fake { info in
            info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        })
        sut.isSceneActive = { _ in true }
        // KVC-setting the view bypasses loadView/viewDidLoad, so nothing loads on its own.
        sut.setValue(UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640)), forKey: "view")
        sut.webView = WKWebView()
        sut.isAppInBackground = { false }
        return sut
    }

    private func withGestures(
        _ gestures: [AppGesture: HAGestureAction],
        _ body: () async throws -> Void
    ) async rethrows {
        let previous = Current.settingsStore.gestures
        Current.settingsStore.gestures = gestures
        defer { Current.settingsStore.gestures = previous }
        try await body()
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    @Test func anEdgeSwipeRunsItsActionOnceItEnds() async {
        await withGestures([.swipeRight: .showSettings]) {
            // Opening Settings asks the server for its configuration through an API cached for it.
            let previousCachedApis = Current.cachedApis
            defer { Current.cachedApis = previousCachedApis }
            let coordinator = MockAppCoordinator()
            let previousCoordinator = Current.sceneManager.appCoordinator.value
            Current.sceneManager.registerAppCoordinator(coordinator)
            defer {
                if let previousCoordinator {
                    Current.sceneManager.registerAppCoordinator(previousCoordinator)
                }
            }
            let sut = makeSUT()
            let edgePan = ScriptedScreenEdgePan()
            edgePan.edges = .left

            sut.screenEdgeGestureRecognizerAction(edgePan)
            #expect(!coordinator.showSettingsCalled)

            edgePan.state = .ended
            sut.screenEdgeGestureRecognizerAction(edgePan)

            let shown = await waitUntil { coordinator.showSettingsCalled }
            #expect(shown)
            withExtendedLifetime(coordinator) {}
        }
    }

    @Test func aSwipeWithoutAnActionDoesNothing() async {
        await withGestures([.swipeRight: .showSettings]) {
            let coordinator = MockAppCoordinator()
            let previousCoordinator = Current.sceneManager.appCoordinator.value
            Current.sceneManager.registerAppCoordinator(coordinator)
            defer {
                if let previousCoordinator {
                    Current.sceneManager.registerAppCoordinator(previousCoordinator)
                }
            }
            let sut = makeSUT()
            let swipe = ScriptedSwipe()
            swipe.direction = .down

            sut.swipe(swipe)
            swipe.state = .ended
            sut.swipe(swipe)

            // A swipe down has no action to run, so nothing comes back through the main queue.
            await withCheckedContinuation { continuation in
                DispatchQueue.main.async { continuation.resume() }
            }
            #expect(!coordinator.showSettingsCalled)
            withExtendedLifetime(coordinator) {}
        }
    }

    @Test func shakingRunsTheShakeAction() async {
        await withGestures([.shake: .showSettings]) {
            let coordinator = MockAppCoordinator()
            let previousCoordinator = Current.sceneManager.appCoordinator.value
            Current.sceneManager.registerAppCoordinator(coordinator)
            defer {
                if let previousCoordinator {
                    Current.sceneManager.registerAppCoordinator(previousCoordinator)
                }
            }
            let sut = makeSUT()

            sut.motionEnded(.remoteControlBeginSeekingForward, with: nil)
            #expect(!coordinator.showSettingsCalled)

            sut.motionEnded(.motionShake, with: nil)

            let shown = await waitUntil { coordinator.showSettingsCalled }
            #expect(shown)
            withExtendedLifetime(coordinator) {}
        }
    }

    @Test func aRotationLaysTheWebViewOutAgainAlongsideIt() {
        let sut = makeSUT()
        let coordinator = StubTransitionCoordinator()

        sut.viewWillTransition(to: CGSize(width: 640, height: 320), with: coordinator)

        #expect(coordinator.alongsideAnimations == 1)
    }
}
