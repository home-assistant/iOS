@testable import HomeAssistant
import SwiftUI
import Testing
import UIKit

@MainActor
struct CameraZoomableViewTests {
    private func waitUntil(timeout: TimeInterval = 30, _ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    private func zoomGestures(in view: UIView) -> CameraZoomGestureOverlay.Coordinator? {
        let coordinator = view.gestureRecognizers?.lazy
            .compactMap { $0.delegate as? CameraZoomGestureOverlay.Coordinator }.first
        return coordinator ?? view.subviews.lazy.compactMap { zoomGestures(in: $0) }.first
    }

    private func makeView() -> CameraZoomableView<Color, EmptyView> {
        CameraZoomableView(controlsVisible: nil) { Color.blue } overlay: { EmptyView() }
    }

    @Test func aHostedStreamTakesPinchesAndDoubleTaps() async {
        let controller = UIHostingController(rootView: makeView())
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.isHidden = false
        controller.view.layoutIfNeeded()
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }

        let isMounted = await waitUntil { zoomGestures(in: controller.view) != nil }
        #expect(isMounted)
        guard let gestures = zoomGestures(in: controller.view) else { return }

        gestures.parent.onPinchBegan(CGPoint(x: 195, y: 422))
        gestures.parent.onPinchChanged(2, CGPoint(x: 195, y: 422))
        gestures.parent.onPinchEnded()
        gestures.parent.onDoubleTap(CGPoint(x: 100, y: 100))
        gestures.parent.onDoubleTap(CGPoint(x: 100, y: 100))
        controller.view.setNeedsLayout()
        controller.view.layoutIfNeeded()
    }

    @Test func endingADragEitherDismissesOrSettlesTheStream() {
        let view = makeView()
        let container = CGSize(width: 390, height: 844)

        view.endDrag(by: CGSize(width: 0, height: CameraZoomState.dismissTranslation + 1), in: container)
        view.endDrag(by: CGSize(width: 0, height: 10), in: container)
    }
}
