import CoreGraphics
@testable import HomeAssistant
import Testing

struct CameraZoomStateTests {
    private let container = CGSize(width: 400, height: 200)
    private let center = CGPoint(x: 200, y: 100)

    @Test func aStreamStartsUnzoomed() {
        let zoom = CameraZoomState()

        #expect(zoom.scale == 1)
        #expect(zoom.offset == .zero)
        #expect(!zoom.isZoomed)
    }

    @Test func pinchingOutAroundTheCenterZoomsInPlace() {
        var zoom = CameraZoomState()

        zoom.pinchBegan()
        zoom.pinchChanged(factor: 2, midpoint: center, in: container)

        #expect(zoom.scale == 2)
        #expect(zoom.offset == .zero)
        #expect(zoom.isZoomed)
    }

    @Test func pinchingOutKeepsThePointUnderTheFingersInPlace() {
        var zoom = CameraZoomState()

        zoom.pinchBegan()
        zoom.pinchChanged(factor: 2, midpoint: CGPoint(x: 300, y: 150), in: container)

        #expect(zoom.offset == CGSize(width: -100, height: -50))
    }

    @Test func aPinchNeverShrinksTheStreamBelowItsSize() {
        var zoom = CameraZoomState()

        zoom.pinchBegan()
        zoom.pinchChanged(factor: 0.5, midpoint: CGPoint(x: 300, y: 150), in: container)
        zoom.pinchEnded(in: container)

        #expect(zoom == CameraZoomState())
    }

    @Test func aSecondPinchBuildsOnTheFirst() {
        var zoom = CameraZoomState()
        zoom.pinchBegan()
        zoom.pinchChanged(factor: 2, midpoint: center, in: container)
        zoom.pinchEnded(in: container)

        zoom.pinchBegan()
        zoom.pinchChanged(factor: 1.5, midpoint: center, in: container)
        zoom.pinchEnded(in: container)

        #expect(zoom.scale == 3)
        #expect(zoom.offset == .zero)
    }

    @Test func aPinchCannotPushTheStreamOffScreen() {
        var zoom = CameraZoomState()

        zoom.pinchBegan()
        zoom.pinchChanged(factor: 4, midpoint: CGPoint(x: 1000, y: 1000), in: container)

        #expect(zoom.offset == CGSize(width: -600, height: -300))
    }

    @Test func aDoubleTapZoomsOnTheTappedPoint() {
        var zoom = CameraZoomState()

        zoom.doubleTap(at: CGPoint(x: 300, y: 150), in: container)

        #expect(zoom.scale == CameraZoomState.doubleTapScale)
        #expect(zoom.offset == CGSize(width: -100, height: -50))
    }

    @Test func aDoubleTapInACornerStopsAtTheEdge() {
        var zoom = CameraZoomState()

        zoom.doubleTap(at: CGPoint(x: 400, y: 200), in: container)

        #expect(zoom.offset == CGSize(width: -200, height: -100))
    }

    @Test func aSecondDoubleTapZoomsBackOut() {
        var zoom = CameraZoomState()
        zoom.doubleTap(at: CGPoint(x: 300, y: 150), in: container)

        zoom.doubleTap(at: center, in: container)

        #expect(zoom == CameraZoomState())
    }

    @Test func draggingAnUnzoomedStreamDoesNotMoveIt() {
        var zoom = CameraZoomState()

        zoom.dragChanged(translation: CGSize(width: 50, height: 20), in: container)
        zoom.dragEnded(in: container)

        #expect(zoom == CameraZoomState())
    }

    @Test func draggingAZoomedStreamPansIt() {
        var zoom = CameraZoomState()
        zoom.doubleTap(at: center, in: container)

        zoom.dragChanged(translation: CGSize(width: 50, height: 20), in: container)
        #expect(zoom.offset == CGSize(width: 50, height: 20))

        zoom.dragEnded(in: container)
        zoom.dragChanged(translation: CGSize(width: 10, height: 10), in: container)
        #expect(zoom.offset == CGSize(width: 60, height: 30))
    }

    @Test func aDragCannotPushTheStreamOffScreen() {
        var zoom = CameraZoomState()
        zoom.doubleTap(at: center, in: container)

        zoom.dragChanged(translation: CGSize(width: 1000, height: -1000), in: container)
        zoom.dragEnded(in: container)

        #expect(zoom.offset == CGSize(width: 200, height: -100))
    }

    @Test func onlyALongDragDownOnAnUnzoomedStreamDismisses() {
        var zoom = CameraZoomState()

        #expect(zoom.dismisses(onDragBy: CGSize(width: 0, height: 150)))
        #expect(!zoom.dismisses(onDragBy: CGSize(width: 0, height: CameraZoomState.dismissTranslation)))
        #expect(!zoom.dismisses(onDragBy: CGSize(width: 150, height: 0)))
        #expect(!zoom.dismisses(onDragBy: CGSize(width: 0, height: -150)))

        zoom.doubleTap(at: center, in: container)
        #expect(!zoom.dismisses(onDragBy: CGSize(width: 0, height: 150)))
    }
}
