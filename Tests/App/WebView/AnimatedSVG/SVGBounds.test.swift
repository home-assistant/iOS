import CoreGraphics
import Foundation
@testable import HomeAssistant
import Testing

/// Extents must contain every frame of an animation, not just its keyframes: masks are rendered
/// into them, so anything outside would be clipped.
struct SVGBoundsTests {
    @Test func rotationCoversEveryAngleInBetween() throws {
        // At 90° the 100×1 bar points straight down, far outside both keyframes' extents.
        let node = try animatedRect(
            width: 100,
            height: 1,
            keyframes: "0% {transform: rotate(0deg)} 100% {transform: rotate(180deg)}"
        )
        let extent = SVGBounds.extent(of: node)
        #expect(extent.contains(CGRect(x: -1, y: 0, width: 2, height: 100)))
        #expect(extent.contains(CGRect(x: -100, y: -1, width: 200, height: 2)))
    }

    @Test func aConstantRotationIsExact() throws {
        // The element's own transform has the same rotation, so every frame is turned by 90°.
        let node = try animatedRect(
            width: 10,
            height: 10,
            keyframes: "0% {transform: rotate(90deg) scale(1)} 100% {transform: rotate(90deg) scale(2)}",
            transform: "rotate(90) scale(1)"
        )
        let extent = SVGBounds.extent(of: node)
        #expect(extent.minX.isApproximately(-20))
        #expect(extent.maxX.isApproximately(0))
        #expect(extent.maxY.isApproximately(20))
    }

    @Test func easingOvershootIsIncluded() throws {
        // This curve's progress reaches 1.5, so the translation goes past its last keyframe.
        let node = try animatedRect(
            width: 1,
            height: 1,
            keyframes: "0% {transform: translate(0px, 0px); animation-timing-function: cubic-bezier(0.5, 0, 0.5, 1.5)} 100% {transform: translate(10px, 0px)}"
        )
        #expect(SVGBounds.extent(of: node).maxX >= 16)
    }

    @Test func aRestingValueTheAnimationLeavesIsIncluded() throws {
        let node = try animatedRect(
            width: 1,
            height: 1,
            keyframes: "0% {transform: translate(10px, 0px)} 100% {transform: translate(20px, 0px)}",
            transform: "translate(-30 0)",
            iterations: "1"
        )
        #expect(SVGBounds.extent(of: node).minX <= -30)
    }

    @Test func aMatrixRestingTransformIsLeftOut() throws {
        let node = try animatedRect(
            width: 1,
            height: 1,
            keyframes: "0% {transform: translate(10px, 0px)} 100% {transform: translate(20px, 0px)}",
            transform: "matrix(1 0 0 1 -30 0)"
        )
        #expect(SVGBounds.extent(of: node).minX == 10)
    }

    private func animatedRect(
        width: Int,
        height: Int,
        keyframes: String,
        transform: String? = nil,
        iterations: String = "infinite"
    ) throws -> SVGNode {
        let transformAttribute = transform.map { " transform=\"\($0)\"" } ?? ""
        let document = try SVGParser.parse(data: Data("""
        <svg viewBox="0 0 1 1"><style>#a {animation: s 1s linear \(iterations)} @keyframes s {\(keyframes)}</style>
        <rect id="a" width="\(width)" height="\(height)"\(transformAttribute)/></svg>
        """.utf8))
        guard case let .group(children) = document.root.content else { throw SVGParser.Error.invalid("no group") }
        return children[0]
    }
}
