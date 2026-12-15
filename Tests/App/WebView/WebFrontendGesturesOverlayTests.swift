@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit
import UIKit.UIGestureRecognizerSubclass

/// The overlay that keeps the configured swipe and screen-edge gestures working over the stand-by view
/// reports the user's action for each, and only once the gesture has ended.
///
/// `.sharedState`: the actions come from the app-wide gesture preferences.
@Suite(.sharedState)
@MainActor
struct WebFrontendGesturesOverlayTests {
    @Test func edgeSwipesReportTheActionsSetForThem() {
        let previous = Current.settingsStore.gestures
        Current.settingsStore.gestures = [.swipeRight: .showSettings, .swipeLeft: .openDebug]
        defer { Current.settingsStore.gestures = previous }
        var actions: [HAGestureAction] = []
        let coordinator = WebFrontendGesturesOverlay { actions.append($0) }.makeCoordinator()
        let fromLeft = ScriptedScreenEdgePan()
        fromLeft.edges = .left
        let fromRight = ScriptedScreenEdgePan()
        fromRight.edges = .right

        coordinator.handleScreenEdgePan(fromLeft)
        #expect(actions.isEmpty)

        fromLeft.state = .ended
        fromRight.state = .ended
        coordinator.handleScreenEdgePan(fromLeft)
        coordinator.handleScreenEdgePan(fromRight)

        #expect(actions == [.showSettings, .openDebug])
    }

    @Test func swipesReportTheirActionOnceEnded() {
        var actions: [HAGestureAction] = []
        let coordinator = WebFrontendGesturesOverlay { actions.append($0) }.makeCoordinator()
        let swipe = ScriptedSwipe()
        swipe.direction = .down

        coordinator.handleSwipe(swipe)
        #expect(actions.isEmpty)

        swipe.state = .ended
        coordinator.handleSwipe(swipe)

        // A swipe down never has an action of its own.
        #expect(actions == [HAGestureAction.none])
        #expect(coordinator.gestureRecognizer(swipe, shouldRecognizeSimultaneouslyWith: UITapGestureRecognizer()))
    }
}
