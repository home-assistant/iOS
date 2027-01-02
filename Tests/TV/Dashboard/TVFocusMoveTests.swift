#if os(tvOS)
import CoreGraphics
@testable import HADashboardTVKit
import SwiftUI
import Testing

struct TVFocusMoveTests {
    /// A floor plan: a lamp at the top, a light to its left and lower, a sensor to its right and lower
    /// still, a lock near the bottom.
    private let frames: [String: CGRect] = [
        "lamp": CGRect(x: 600, y: 10, width: 68, height: 68),
        "light": CGRect(x: 250, y: 250, width: 68, height: 68),
        "sensor": CGRect(x: 700, y: 480, width: 120, height: 50),
        "lock": CGRect(x: 450, y: 700, width: 68, height: 68),
    ]

    @Test(arguments: [
        ("lamp", MoveCommandDirection.down, "sensor"),
        ("lamp", .left, "light"),
        ("light", .right, "lamp"),
        ("light", .down, "lock"),
        ("sensor", .down, "lock"),
        ("sensor", .up, "lamp"),
        ("lock", .up, "sensor"),
    ])
    func goesToTheNearestOneAhead(start: String, direction: MoveCommandDirection, expected: String) {
        #expect(TVFocusMove.next(from: start, towards: direction, among: frames) == expected)
    }

    @Test(arguments: [("lamp", MoveCommandDirection.up), ("lock", .down), ("light", .left)])
    func leavesThePictureAtItsEdge(start: String, direction: MoveCommandDirection) {
        #expect(TVFocusMove.next(from: start, towards: direction, among: frames) == nil)
    }

    @Test func goesNowhereFromSomethingThatIsGone() {
        #expect(TVFocusMove.next(from: "door", towards: .down, among: frames) == nil)
    }
}
#endif
