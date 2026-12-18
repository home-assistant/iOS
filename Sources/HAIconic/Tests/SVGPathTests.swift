import CoreGraphics
import HAIconic
import Testing

/// Reading the `d` of the brand logos' SVG paths.
struct SVGPathTests {
    @Test func absoluteAndRelativeLinesEndWhereTheySay() throws {
        let path = try #require(SVGPath.cgPath(from: "M1 2 L4 6 l1-1 H10 v3 h-2 V0 z"))
        #expect(path.boundingBoxOfPath == CGRect(x: 1, y: 0, width: 9, height: 8))
    }

    @Test func pairsAfterAMoveAreLines() throws {
        let path = try #require(SVGPath.cgPath(from: "m1 1 2 0 0 2"))
        #expect(path.boundingBoxOfPath == CGRect(x: 1, y: 1, width: 2, height: 2))
    }

    @Test func numbersThatRunTogetherAreToldApart() throws {
        // `-1-1` is two numbers, and so is `.5.5`.
        let path = try #require(SVGPath.cgPath(from: "M4 4l-1-1l.5.5"))
        #expect(path.currentPoint == CGPoint(x: 3.5, y: 3.5))
    }

    @Test func aRelativeMoveAfterACloseStartsFromTheSubpathStart() throws {
        let path = try #require(SVGPath.cgPath(from: "M2 2 L4 2 L4 4 Z m1 1 l1 0"))
        #expect(path.currentPoint == CGPoint(x: 4, y: 3))
    }

    @Test func curvesAreReadInSixes() throws {
        let absolute = try #require(SVGPath.cgPath(from: "M0 0 C0 10 10 10 10 0"))
        let relative = try #require(SVGPath.cgPath(from: "M0 0 c0 10 10 10 10 0"))
        #expect(absolute.currentPoint == CGPoint(x: 10, y: 0))
        #expect(absolute.boundingBoxOfPath == relative.boundingBoxOfPath)
        #expect(SVGPath.cgPath(from: "M0 0 C0 10 10 10 10") == nil)
    }

    @Test(arguments: [
        "",
        "L1 1",
        "M1",
        "M0 0 A1 1 0 0 1 2 2",
        "M0 0 S1 1 2 2",
        "M0 0 Q1 1 2 2",
        "M0 0 L1 x",
        "M0 0 Z 1",
        "M0 0 H",
    ])
    func whatItCannotReadGivesNoPath(data: String) {
        #expect(SVGPath.cgPath(from: data) == nil)
    }
}
