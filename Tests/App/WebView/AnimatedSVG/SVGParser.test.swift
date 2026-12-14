import CoreGraphics
import Foundation
@testable import HomeAssistant
import Testing

struct SVGParserTests {
    // MARK: - Bundled assets

    /// Every animated SVG the app plays must stay inside the supported subset. A new export that
    /// uses something else fails here, with the feature named in the error.
    @Test(arguments: AnimatedSVGFidelityTests.animatedResources)
    func bundledAnimatedSVGParses(resourceName: String) throws {
        let url = try #require(Bundle.main.url(forResource: resourceName, withExtension: "svg"))
        let document = try SVGParser.parse(contentsOf: url)
        #expect(!animatedNodes(in: document.root).isEmpty)
    }

    @Test func loadingLogoMatchesItsCSS() throws {
        let url = try #require(Bundle.main.url(
            forResource: HomeAssistantStandByView.loadingLogoResourceName,
            withExtension: "svg"
        ))
        let document = try SVGParser.parse(contentsOf: url)

        #expect(document.viewBox == CGRect(x: 0, y: 0, width: 120, height: 120))
        #expect(document.masks.count == 1)
        let animated = animatedNodes(in: document.root)
        #expect(animated.map(\.id) == ["eBNiluYIdSR11_ts", "eBNiluYIdSR13_ts", "eBNiluYIdSR15_ts"])
        let first = try #require(animated.first?.animation)
        #expect(first.duration == 1.3)
        #expect(first.iterationCount == .infinity)
        #expect(first.fillMode == .forwards)
        let track = try #require(first.tracks.first)
        #expect(track.property == .transform)
        let offsets = track.keyframes.map { CGFloat($0.offset) }
        #expect(zip(offsets, [0, 0.15384615, 0.38461538, 1]).allSatisfy { $0.isApproximately($1) })
        let easeOut = SVGTimingFunction(x1: 0.39, y1: 0.575, x2: 0.565, y2: 1)
        #expect(track.keyframes.map(\.timing) == [easeOut, easeOut, .linear, .linear])
        guard case let .transform(peak) = track.keyframes[1].value else {
            Issue.record("Expected a transform keyframe")
            return
        }
        #expect(peak == [.translate(50, 69.634804), .scale(1.3, 1.3)])
    }

    // MARK: - Path data

    @Test func pathAcceptsCompactNumbersAndImplicitCommands() throws {
        // `1.5.5` is two numbers, `-2-3` is two numbers, and pairs after a moveto are linetos.
        let path = try SVGPathParser.path(from: "M1.5.5-2-3l4,0z")
        #expect(path.boundingBoxOfPath == CGRect(x: -2, y: -3, width: 4, height: 3.5))
    }

    @Test func pathRelativeCommandsAccumulate() throws {
        let path = try SVGPathParser.path(from: "m10 10 h5 v5 H0 V0 Z")
        #expect(path.boundingBoxOfPath == CGRect(x: 0, y: 0, width: 15, height: 15))
    }

    @Test func pathArcSweepsTheWayTheFlagsSay() throws {
        // Sweep 1 runs in the positive-angle direction, which in SVG's y-down space passes above.
        let upper = try SVGPathParser.path(from: "M0,0 A10,10 0 0 1 20,0")
        #expect(upper.boundingBoxOfPath.minY.isApproximately(-10))
        let lower = try SVGPathParser.path(from: "M0,0 A10,10 0 0 0 20,0")
        #expect(lower.boundingBoxOfPath.maxY.isApproximately(10))
        // Flags can be written without separators.
        let compact = try SVGPathParser.path(from: "M0,0a10 10 0 0120 0")
        #expect(compact.boundingBoxOfPath.minY.isApproximately(-10))
    }

    @Test func pathSmoothCurvesReflectTheirControlPoint() throws {
        let path = try SVGPathParser.path(from: "M0,0 C0,10 10,10 10,0 S20,-10 20,0")
        #expect(path.boundingBoxOfPath.minY < -5)
        #expect(path.boundingBoxOfPath.maxY > 5)
    }

    @Test func pathRejectsGarbage() {
        #expect(throws: SVGParser.Error.self) { try SVGPathParser.path(from: "10 10 L 5 5") }
        #expect(throws: SVGParser.Error.self) { try SVGPathParser.path(from: "M0,0 L5") }
    }

    // MARK: - Values

    @Test func transformListAppliesRightToLeft() throws {
        let (transform, functions) = try SVGValueParser.transformAttribute("translate(10,0) scale(2)")
        #expect(CGPoint(x: 1, y: 0).applying(transform) == CGPoint(x: 12, y: 0))
        #expect(functions == [.translate(10, 0), .scale(2, 2)])
    }

    @Test func matrixTransformHasNoAnimatableFunctions() throws {
        let (transform, functions) = try SVGValueParser.transformAttribute("matrix(1 0 0 1 5 6)")
        #expect(transform == CGAffineTransform(translationX: 5, y: 6))
        #expect(functions == nil)
    }

    @Test func colorsParse() throws {
        let blue = try SVGValueParser.color("#18bcf2")
        #expect(blue.components?.map { ($0 * 255).rounded() } == [0x18, 0xBC, 0xF2, 255])
        #expect(color("#fff")?.components?.allSatisfy { $0 == 1 } == true)
        #expect(color("rgba(255, 0, 0, 0.5)")?.alpha == 0.5)
        #expect((try? SVGValueParser.paint("none")) == .some(nil))
    }

    @Test func luminanceUsesSRGBCoefficients() throws {
        #expect(luminance("#ffffff").isApproximately(1))
        #expect(luminance("#000000").isApproximately(0))
        #expect(luminance("#00ff00").isApproximately(0.7154))
    }

    // MARK: - Animations

    @Test func keyframesMissingTheEndsUseTheRestingValue() throws {
        let document = try parse("""
        <svg viewBox="0 0 10 10"><style>
        #a {animation: fade 1s ease-in 2 alternate both}
        @keyframes fade { 50% {opacity: 0.2} }
        </style><rect id="a" width="10" height="10" opacity="0.8"/></svg>
        """)
        let animation = try #require(animatedNodes(in: document.root).first?.animation)
        #expect(animation.iterationCount == 2)
        #expect(animation.direction == .alternate)
        #expect(animation.fillMode == .both)
        let keyframes = try #require(animation.tracks.first?.keyframes)
        #expect(keyframes.map(\.offset) == [0, 0.5, 1])
        #expect(keyframes.map(\.timing) == [.easeIn, .easeIn, .easeIn])
        let values = keyframes.compactMap { keyframe -> CGFloat? in
            guard case let .number(value) = keyframe.value else { return nil }
            return value
        }
        #expect(values == [0.8, 0.2, 0.8])
    }

    @Test func cssRulesFollowTheCascade() throws {
        let document = try parse("""
        <svg viewBox="0 0 10 10"><style>.c {fill: #00f} #s {fill: #0f0}</style>
        <rect id="s" class="c" width="1" height="1" fill="#f00" style="stroke: #fff"/>
        <rect class="c" width="1" height="1" fill="#f00"/></svg>
        """)
        guard case let .group(children) = document.root.content,
              case let .shape(_, idPaint) = children[0].content,
              case let .shape(_, classPaint) = children[1].content else {
            Issue.record("Expected two shapes")
            return
        }
        #expect(idPaint.fill == color("#0f0"))
        #expect(idPaint.stroke == color("#fff"))
        #expect(classPaint.fill == color("#00f"))
    }

    @Test func paintIsInheritedFromGroups() throws {
        let document = try parse("""
        <svg viewBox="0 0 10 10"><g fill="#f00" stroke="#00f" stroke-width="3">
        <circle r="2" stroke-width="1"/></g></svg>
        """)
        guard case let .group(groups) = document.root.content,
              case let .group(shapes) = groups[0].content,
              case let .shape(_, paint) = shapes[0].content else {
            Issue.record("Expected a shape in a group")
            return
        }
        #expect(paint.fill == color("#f00"))
        #expect(paint.stroke == color("#00f"))
        #expect(paint.strokeWidth == 1)
    }

    // MARK: - Unsupported features fail loudly

    @Test(arguments: [
        // Gradient paint.
        """
        <svg viewBox="0 0 1 1"><defs><linearGradient id="g"/></defs><rect width="1" height="1" fill="url(#g)"/></svg>
        """,
        // Text.
        #"<svg viewBox="0 0 1 1"><text>Hi</text></svg>"#,
        // Filters.
        #"<svg viewBox="0 0 1 1"><rect width="1" height="1" filter="url(#f)"/></svg>"#,
        // SMIL.
        #"<svg viewBox="0 0 1 1"><rect width="1" height="1"><animate attributeName="x"/></rect></svg>"#,
        // `<use>`.
        ##"<svg viewBox="0 0 1 1"><use href="#a"/></svg>"##,
        // Stepped easing.
        """
        <svg viewBox="0 0 1 1"><style>#a {animation: s 1s steps(4) infinite}
        @keyframes s {0% {opacity: 0} 100% {opacity: 1}}</style><rect id="a" width="1" height="1"/></svg>
        """,
        // Two animations on one element.
        """
        <svg viewBox="0 0 1 1"><style>#a {animation: s 1s, t 2s}
        @keyframes s {0% {opacity: 0} 100% {opacity: 1}}</style><rect id="a" width="1" height="1"/></svg>
        """,
        // Keyframes whose transform functions differ (CSS would fall back to matrix interpolation).
        """
        <svg viewBox="0 0 1 1"><style>#a {animation: s 1s infinite}
        @keyframes s {0% {transform: translate(1px,1px)} 100% {transform: rotate(90deg)}}</style>
        <g id="a"/></svg>
        """,
        // Path morphing.
        """
        <svg viewBox="0 0 1 1"><style>#a {animation: s 1s infinite}
        @keyframes s {0% {d: path("M0,0")} 100% {d: path("M1,1")}}</style><path id="a" d="M0,0"/></svg>
        """,
        // Selectors beyond #id and .class.
        #"<svg viewBox="0 0 1 1"><style>g > rect {fill: red}</style></svg>"#,
    ])
    func unsupportedFeaturesThrow(svg: String) {
        #expect {
            try parse(svg)
        } throws: { error in
            guard case .unsupported = error as? SVGParser.Error else { return false }
            return true
        }
    }

    // MARK: - Helpers

    private func color(_ value: String) -> CGColor? {
        try? SVGValueParser.color(value)
    }

    private func luminance(_ value: String) -> CGFloat {
        color(value).map(SVGValueParser.luminance(of:)) ?? -1
    }

    private func parse(_ svg: String) throws -> SVGDocument {
        try SVGParser.parse(data: Data(svg.utf8))
    }

    private func animatedNodes(in node: SVGNode) -> [SVGNode] {
        let own = node.animation == nil ? [] : [node]
        guard case let .group(children) = node.content else { return own }
        return own + children.flatMap(animatedNodes)
    }
}

extension CGFloat {
    func isApproximately(_ other: CGFloat, tolerance: CGFloat = 0.001) -> Bool {
        abs(self - other) <= tolerance
    }
}
