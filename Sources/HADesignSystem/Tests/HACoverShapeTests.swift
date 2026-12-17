@testable import HADesignSystem
import SwiftUI
import XCTest

/// Where a cover's handle is for a value, and the value under a point: the geometry of the
/// frontend's cover shapes.
final class HACoverShapeTests: XCTestCase {
    func testAValueGoesToItsHandleAndBack() {
        for shape in HACoverShape.allCases {
            for value in [0.0, 25, 50, 100] {
                // The awning's hem never goes all the way up, so its lowest values share a place.
                if shape == .awning, value == 0 {
                    continue
                }
                XCTAssertEqual(
                    shape.value(at: shape.handlePoint(at: value)),
                    value,
                    accuracy: 0.001,
                    "\(shape) \(value)"
                )
            }
        }
    }

    func testCoversThatRollUpHaveTheirHandleJustAboveTheirEdge() {
        XCTAssertEqual(HACoverShape.panel.handlePoint(at: 0), CGPoint(x: 100, y: 188))
        XCTAssertEqual(HACoverShape.roller.handlePoint(at: 100), CGPoint(x: 100, y: 18))
        XCTAssertEqual(HACoverShape.garage.handlePoint(at: 50).y, 103, accuracy: 0.001)
    }

    func testAnAwningComesDownToOpen() {
        XCTAssertEqual(HACoverShape.awning.handlePoint(at: 100).y, 172, accuracy: 0.001)
        XCTAssertEqual(HACoverShape.awning.handlePoint(at: 0).y, 18, accuracy: 0.001)
        XCTAssertEqual(HACoverShape.awning.opening, .down)
    }

    func testACurtainAndAGateMoveSideways() {
        XCTAssertEqual(HACoverShape.curtain.handlePoint(at: 0).x, 190, accuracy: 0.001)
        XCTAssertEqual(HACoverShape.curtain.handlePoint(at: 100).x, 32, accuracy: 0.001)
        XCTAssertEqual(HACoverShape.gate.handlePoint(at: 100).x, 38, accuracy: 0.001)
        XCTAssertTrue(HACoverShape.curtain.isHorizontal)
        XCTAssertTrue(HACoverShape.gate.isHorizontal)
        XCTAssertFalse(HACoverShape.venetian.isHorizontal)
    }

    func testOnlyTheSlatsHaveAGaugeAndNoTargetLine() {
        for shape in HACoverShape.allCases {
            XCTAssertEqual(shape.hasGauge, shape == .slats)
            XCTAssertEqual(shape.targetLine(at: 40) == nil, shape == .slats)
        }
        XCTAssertEqual(HACoverShape.slats.handlePoint(at: 0), CGPoint(x: 176, y: 174))
        XCTAssertEqual(HACoverShape.slats.handlePoint(at: 100).y, 26, accuracy: 0.001)
    }
}
