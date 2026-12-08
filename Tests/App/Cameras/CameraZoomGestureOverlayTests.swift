@testable import HomeAssistant
import SwiftUI
import Testing
import UIKit
import UIKit.UIGestureRecognizerSubclass

/// The transparent layer over the camera stream that turns pinches and double taps into zoom
/// callbacks, with the touch location in the overlay's coordinates.
@MainActor
struct CameraZoomGestureOverlayTests {
    private final class Recorded {
        var began: [CGPoint] = []
        var changed: [(scale: CGFloat, location: CGPoint)] = []
        var ended = 0
        var doubleTaps: [CGPoint] = []
    }

    private func overlay(_ recorded: Recorded) -> CameraZoomGestureOverlay {
        CameraZoomGestureOverlay(
            onPinchBegan: { recorded.began.append($0) },
            onPinchChanged: { recorded.changed.append(($0, $1)) },
            onPinchEnded: { recorded.ended += 1 },
            onDoubleTap: { recorded.doubleTaps.append($0) }
        )
    }

    @Test func pinchesReportEachPhase() {
        let recorded = Recorded()
        let coordinator = CameraZoomGestureOverlay.Coordinator(parent: overlay(recorded))
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        let pinch = ScriptedPinchGestureRecognizer(location: CGPoint(x: 40, y: 30), view: view)

        for state in [UIGestureRecognizer.State.began, .changed, .ended, .cancelled, .failed, .possible] {
            pinch.scriptedState = state
            pinch.scriptedScale = 2
            coordinator.handlePinch(pinch)
        }

        #expect(recorded.began == [CGPoint(x: 40, y: 30)])
        #expect(recorded.changed.map(\.scale) == [2])
        #expect(recorded.changed.map(\.location) == [CGPoint(x: 40, y: 30)])
        #expect(recorded.ended == 3)
        #expect(coordinator.gestureRecognizer(pinch, shouldRecognizeSimultaneouslyWith: UITapGestureRecognizer()))
    }

    @Test func aPinchWithoutAViewIsIgnored() {
        let recorded = Recorded()
        let coordinator = CameraZoomGestureOverlay.Coordinator(parent: overlay(recorded))
        let pinch = ScriptedPinchGestureRecognizer(location: .zero, view: nil)
        pinch.scriptedState = .began

        coordinator.handlePinch(pinch)

        #expect(recorded.began.isEmpty)
    }

    @Test func onlyARecognizedDoubleTapZooms() {
        let recorded = Recorded()
        let coordinator = CameraZoomGestureOverlay.Coordinator(parent: overlay(recorded))
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        let tap = ScriptedTapGestureRecognizer(location: CGPoint(x: 10, y: 20), view: view)

        tap.scriptedState = .possible
        coordinator.handleDoubleTap(tap)
        tap.scriptedState = .recognized
        coordinator.handleDoubleTap(tap)

        #expect(recorded.doubleTaps == [CGPoint(x: 10, y: 20)])
    }

    @Test func theOverlayInstallsBothGestures() {
        let recorded = Recorded()
        let controller = UIHostingController(rootView: overlay(recorded))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        window.rootViewController = controller
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        controller.view.layoutIfNeeded()

        var stack: [UIView] = [controller.view]
        var recognizers: [UIGestureRecognizer] = []
        while let next = stack.popLast() {
            recognizers += next.gestureRecognizers ?? []
            stack += next.subviews
        }
        #expect(recognizers.contains { $0 is UIPinchGestureRecognizer })
        #expect(recognizers.contains { ($0 as? UITapGestureRecognizer)?.numberOfTapsRequired == 2 })
    }
}
