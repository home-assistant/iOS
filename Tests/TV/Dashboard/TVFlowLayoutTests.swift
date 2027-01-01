#if os(tvOS)
import CoreGraphics
@testable import HADashboardTVKit
import Testing

struct TVFlowLayoutTests {
    @Test func goesOnToTheNextLineWhenThereIsNoRoom() {
        let size = CGSize(width: 40, height: 10)
        let origins = TVFlowLayout.origins(of: [size, size, size], width: 100, spacing: 10, lineSpacing: 5)
        #expect(origins == [CGPoint(x: 0, y: 0), CGPoint(x: 50, y: 0), CGPoint(x: 0, y: 15)])
    }

    @Test func somethingWiderThanTheRoomHasALineOfItsOwn() {
        let sizes = [CGSize(width: 200, height: 10), CGSize(width: 40, height: 10)]
        let origins = TVFlowLayout.origins(of: sizes, width: 100, spacing: 10, lineSpacing: 5)
        #expect(origins == [CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 15)])
    }
}
#endif
