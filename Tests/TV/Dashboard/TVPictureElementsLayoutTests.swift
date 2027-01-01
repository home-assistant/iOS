#if os(tvOS)
import CoreGraphics
@testable import HADashboardTVKit
import Testing

struct TVPictureElementsLayoutTests {
    private let picture = CGSize(width: 1000, height: 500)
    private let size = CGSize(width: 100, height: 60)

    private func origin(_ style: [String: String]) -> CGPoint {
        TVPictureElementsLayout.origin(of: size, style: PictureElementStyle(style), in: picture)
    }

    @Test func centresAnElementOnItsPlace() {
        #expect(origin(["left": "50%", "top": "40%"]) == CGPoint(x: 450, y: 170))
    }

    @Test func aTransformOfNoneIsTheTopLeftCorner() {
        #expect(origin(["left": "50%", "top": "40%", "transform": "none"]) == CGPoint(x: 500, y: 200))
    }

    /// A pixel of the browser is two points here, as for everything else that is drawn.
    @Test func pixelsAreScaledToTheTelevision() {
        #expect(origin(["left": "120px", "top": "100px", "transform": "none"]) == CGPoint(x: 240, y: 200))
    }

    @Test(arguments: [
        (["left": "0%", "top": "0%"], CGPoint(x: 0, y: 0)),
        (["left": "100%", "top": "100%"], CGPoint(x: 900, y: 440)),
    ])
    func anElementAtTheEdgeStaysWhole(style: [String: String], expected: CGPoint) {
        #expect(origin(style) == expected)
    }

    @Test func anElementLargerThanThePictureStartsAtItsCorner() {
        let origin = TVPictureElementsLayout.origin(
            of: CGSize(width: 1200, height: 60),
            style: PictureElementStyle(["left": "50%", "top": "50%"]),
            in: picture
        )
        #expect(origin == CGPoint(x: 0, y: 220))
    }
}
#endif
