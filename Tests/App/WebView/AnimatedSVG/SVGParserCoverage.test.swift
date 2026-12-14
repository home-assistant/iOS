// swiftformat:disable hoistTry
import CoreGraphics
import Foundation
@testable import HomeAssistant
import Testing

/// The parts of the SVG subset the loading logo doesn't use, so a future export that does is known to
/// parse correctly, and everything outside the subset is known to fail loudly.
struct SVGParserCoverageTests {
    // MARK: - Documents that parse

    @Test func sizeFallsBackToWidthAndHeight() throws {
        let document = try parse(#"<svg width="40px" height="20"><title>t</title><desc>d</desc></svg>"#)
        #expect(document.viewBox == CGRect(x: 0, y: 0, width: 40, height: 20))
    }

    @Test func basicShapesHaveTheirGeometry() throws {
        let document = try parse("""
        <svg viewBox="0 0 100 100">
        <rect x="1" y="2" width="10" height="20" rx="2"/>
        <rect width="5" height="5" ry="1"/>
        <ellipse cx="50" cy="50" rx="10" ry="5"/>
        <line x1="1" y1="2" x2="3" y2="8"/>
        <polyline points="0,0 10,0 10,10"/>
        <polygon points="0 0 5 5 0 5"/>
        </svg>
        """)
        let boxes = shapes(in: document.root).map(\.path.boundingBoxOfPath)
        #expect(boxes == [
            CGRect(x: 1, y: 2, width: 10, height: 20),
            CGRect(x: 0, y: 0, width: 5, height: 5),
            CGRect(x: 40, y: 45, width: 20, height: 10),
            CGRect(x: 1, y: 2, width: 2, height: 6),
            CGRect(x: 0, y: 0, width: 10, height: 10),
            CGRect(x: 0, y: 0, width: 5, height: 5),
        ])
    }

    @Test func strokeAndFillPropertiesApply() throws {
        let document = try parse("""
        <svg viewBox="0 0 10 10"><path d="M0,0L5,5" fill="#f00" fill-opacity="0.5" fill-rule="evenodd"
        stroke="rgb(100%, 0%, 0%)" stroke-opacity="50%" stroke-width="2px" stroke-linejoin="bevel"
        stroke-miterlimit="8" stroke-dasharray="1 2 3" stroke-dashoffset="4"/>
        <path d="M0,0" stroke-dasharray="none"/><path d="M0,0" stroke-dasharray="0 0"/></svg>
        """)
        let paints = shapes(in: document.root).map(\.paint)
        let paint = try #require(paints.first)
        #expect(paint.fillOpacity == 0.5)
        #expect(paint.resolvedFill?.alpha == 0.5)
        #expect(paint.fillRuleEvenOdd)
        #expect(paint.strokeOpacity == 0.5)
        #expect(paint.resolvedStroke?.alpha == 0.5)
        #expect(paint.strokeWidth == 2)
        #expect(paint.lineJoin == .bevel)
        #expect(paint.miterLimit == 8)
        #expect(paint.dashArray == [1, 2, 3, 1, 2, 3])
        #expect(paint.dashOffset == 4)
        #expect(paints[1].dashArray.isEmpty)
        #expect(paints[2].dashArray.isEmpty)
    }

    @Test func cssTransformPropertyAndHiddenElements() throws {
        let document = try parse("""
        <svg viewBox="0 0 10 10"><g style="transform: translateX(2px) scaleY(2); opacity: 50%">
        <rect width="1" height="1"/></g><rect width="1" height="1" display="none"/></svg>
        """)
        guard case let .group(children) = document.root.content else {
            Issue.record("Expected a group")
            return
        }
        #expect(children.count == 1)
        #expect(children[0].transform == CGAffineTransform(a: 1, b: 0, c: 0, d: 2, tx: 2, ty: 0))
        #expect(children[0].opacity == 0.5)
    }

    @Test func masksAndClipPathsAreRegisteredWherever() throws {
        let document = try parse("""
        <svg viewBox="0 0 10 10"><defs><title>t</title>
        <mask id="m" mask-type="alpha"><rect width="5" height="5"/></mask>
        <clipPath id="c" clip-rule="evenodd"><rect width="5" height="5"/></clipPath>
        <mask><rect width="1" height="1"/></mask></defs>
        <rect width="10" height="10" mask="url(#m)" clip-path="url(#c)"/>
        <rect width="10" height="10" mask="none"/></svg>
        """)
        #expect(document.masks.keys.sorted() == ["c", "m"])
        let shape = try #require(shapes(in: document.root).first)
        #expect(shape.node.maskID == "m")
        #expect(shape.node.clipPathID == "c")
    }

    @Test func animationLonghandsApply() throws {
        let animation = try animation(
            rule: """
            animation-name: s; animation-duration: 2s; animation-delay: 100ms;
            animation-timing-function: ease-out; animation-iteration-count: 3; animation-direction: reverse;
            animation-fill-mode: both; animation-play-state: running
            """,
            keyframes: "0% {opacity: 0} 100% {opacity: 1}"
        )
        #expect(animation.duration == 2)
        #expect(animation.delay == 0.1)
        #expect(animation.iterationCount == 3)
        #expect(animation.direction == .reverse)
        #expect(animation.fillMode == .both)
        #expect(animation.tracks.first?.keyframes.first?.timing == .easeOut)
    }

    @Test func animationShorthandKeywords() throws {
        let animation = try animation(
            rule: "animation: s 1s 0.5s ease-in-out infinite alternate-reverse backwards running",
            keyframes: "from {opacity: 0} to {opacity: 1}"
        )
        #expect(animation.delay == 0.5)
        #expect(animation.iterationCount == .infinity)
        #expect(animation.direction == .alternateReverse)
        #expect(animation.fillMode == .backwards)
    }

    /// The shorthand resets the longhands declared before it, and longhands after it override it.
    @Test func animationShorthandAndLonghandsFollowDeclarationOrder() throws {
        let reset = try animation(
            rule: "animation-iteration-count: infinite; animation: s 1s",
            keyframes: "to {opacity: 0}"
        )
        #expect(reset.iterationCount == 1)
        let overridden = try animation(
            rule: "animation: s 1s; animation-iteration-count: infinite",
            keyframes: "to {opacity: 0}"
        )
        #expect(overridden.iterationCount == .infinity)
    }

    @Test func zeroDurationAnimationsAreIgnored() throws {
        let document = try parse("""
        <svg viewBox="0 0 1 1"><style>#a {animation: s 0s} #b {animation: none}
        @keyframes s {to {opacity: 0}}</style><rect id="a"/><rect id="b"/></svg>
        """)
        #expect(shapes(in: document.root).allSatisfy { $0.node.animation == nil })
    }

    @Test func paintAnimationsStartFromTheShapesPaint() throws {
        let document = try parse("""
        <svg viewBox="0 0 10 10"><style>
        #a {animation: s 1s infinite}
        @keyframes s {50% {fill: #fff; stroke-dashoffset: 3; transform: translate(1px, 1px)}}
        </style><path id="a" d="M0,0L5,5" fill="#000" stroke-dashoffset="1" transform="translate(0 0)"/></svg>
        """)
        let tracks = try #require(shapes(in: document.root).first?.node.animation?.tracks)
        #expect(Set(tracks.map(\.property)) == [.fill, .strokeDashOffset, .transform])
        let dashes = tracks.first { $0.property == .strokeDashOffset }?.keyframes.compactMap { keyframe -> CGFloat? in
            guard case let .number(value) = keyframe.value else { return nil }
            return value
        }
        #expect(dashes == [1, 3, 1])
    }

    // MARK: - Path data

    @Test func quadraticAndSmoothQuadraticCurves() throws {
        let path = try SVGPathParser.path(from: "M0,0 Q5,10 10,0 T20,0 t10,0")
        #expect(path.boundingBoxOfPath.minY < -1)
        #expect(path.boundingBoxOfPath.maxY > 1)
    }

    @Test func exponentsAndSigns() throws {
        let path = try SVGPathParser.path(from: "M1e1,1E-1L+2e+1,3")
        #expect(path.boundingBoxOfPath == CGRect(x: 10, y: 0.1, width: 10, height: 2.9))
    }

    @Test(arguments: [
        ("M0,0 A10,10 0 1 1 20,0", CGPoint(x: 20, y: 0)),
        ("M0,0 A10,10 0 1 0 20,0", CGPoint(x: 20, y: 0)),
        ("M0,0 A10,5 30 0 1 20,0", CGPoint(x: 20, y: 0)),
        // Quarter turns both ways, so each sweep direction has to wrap its angle once.
        ("M10,0 A10,10 0 0 1 0,10", CGPoint(x: 0, y: 10)),
        ("M0,10 A10,10 0 0 1 10,0", CGPoint(x: 10, y: 0)),
        ("M10,0 A10,10 0 0 0 0,10", CGPoint(x: 0, y: 10)),
        ("M0,10 A10,10 0 0 0 10,0", CGPoint(x: 10, y: 0)),
        ("M10,0 A10,10 0 1 1 0,10", CGPoint(x: 0, y: 10)),
        // Radii too small to reach the end point are scaled up.
        ("M0,0 A1,1 0 0 1 20,0", CGPoint(x: 20, y: 0)),
    ])
    func arcsReachTheirEndPoint(data: String, end: CGPoint) throws {
        let path = try SVGPathParser.path(from: data)
        #expect(path.currentPoint.x.isApproximately(end.x))
        #expect(path.currentPoint.y.isApproximately(end.y))
    }

    @Test func degenerateArcs() throws {
        // A zero radius is a straight line; an arc to the current point draws nothing.
        #expect(try SVGPathParser.path(from: "M0,0 A0,5 0 0 1 10,0").boundingBoxOfPath.height == 0)
        #expect(try SVGPathParser.path(from: "M3,3 A5,5 0 0 1 3,3").currentPoint == CGPoint(x: 3, y: 3))
    }

    // MARK: - Values

    @Test func transformAttributeFunctions() throws {
        let rotate = try SVGValueParser.transformAttribute("rotate(90)")
        #expect(rotate.functions == [.rotate(90)])
        let around = try SVGValueParser.transformAttribute("rotate(90 5 5)")
        #expect(around.functions == nil)
        #expect(CGPoint(x: 5, y: 5).applying(around.transform).x.isApproximately(5))
        #expect(try SVGValueParser.transformAttribute("skewX(45)").transform.c.isApproximately(1))
        #expect(try SVGValueParser.transformAttribute("skewY(45)").transform.b.isApproximately(1))
        #expect(try SVGValueParser.transformAttribute("translate(3) scale(2 3)").functions == [
            .translate(3, 0), .scale(2, 3),
        ])
    }

    @Test func cssTransformFunctions() throws {
        #expect(try SVGValueParser.cssTransform("none").isEmpty)
        #expect(try SVGValueParser.cssTransform("translateY(2px) scaleX(2) scale(3)") == [
            .translate(0, 2), .scale(2, 1), .scale(3, 3),
        ])
        let angles = try SVGValueParser.cssTransform("rotate(0) rotate(0.25turn) rotate(100grad) rotate(3.14159265rad)")
        #expect(zip(angles, [0, 90, 90, 180]).allSatisfy { function, degrees in
            guard case let .rotate(value) = function else { return false }
            return value.isApproximately(CGFloat(degrees), tolerance: 0.01)
        })
    }

    @Test func colorForms() throws {
        #expect(try SVGValueParser.color("orange").components?.map { ($0 * 255).rounded() } == [255, 165, 0, 255])
        #expect(try SVGValueParser.color("#f008").alpha.isApproximately(0x88 / 255))
        #expect(try SVGValueParser.color("#ff000080").alpha.isApproximately(0x80 / 255))
        #expect(try SVGValueParser.number("50%") == 0.5)
    }

    @Test func timeForms() throws {
        #expect(try SVGValueParser.time("1.5s") == 1.5)
        #expect(try SVGValueParser.time("250ms") == 0.25)
        #expect(try SVGValueParser.timingFunction("ease") == .ease)
        #expect(try SVGValueParser.timingFunction("ease-in") == .easeIn)
        let reversed = SVGTimingFunction.easeIn.reversed
        #expect([reversed.x1, reversed.y1, reversed.x2, reversed.y2].map { ($0 * 100).rounded() } == [0, 0, 58, 100])
    }

    @Test func styleSheetCommentsAndImportant() throws {
        var styleSheet = SVGStyleSheet()
        try styleSheet.append(css: "/* a */ .c, #i { fill: red !important; : x; bare } /* never closed")
        #expect(styleSheet.declarations(id: nil, classNames: ["c"]) == [
            SVGStyleSheet.Declaration(property: "fill", value: "red", isImportant: true),
        ])
        #expect(styleSheet.declarations(id: "i", classNames: []).count == 1)
        #expect(styleSheet.declarations(id: nil, classNames: ["other"]).isEmpty)
    }

    /// Equal-specificity rules apply in stylesheet order, whatever the order of the `class` attribute.
    @Test func classRulesFollowStylesheetOrder() throws {
        let document = try parse("""
        <svg viewBox="0 0 1 1"><style>.a {fill: #f00} .b {fill: #00f}</style><rect class="b a"/></svg>
        """)
        #expect(shapes(in: document.root).first?.paint.fill == color("#00f"))
    }

    @Test func importantDeclarationsWin() throws {
        let document = try parse("""
        <svg viewBox="0 0 1 1"><style>.c {fill: #f00 !important} #i {fill: #0f0}
        @keyframes s {0% {opacity: 0.5 !important} 100% {opacity: 1}}
        #k {animation: s 1s infinite}</style>
        <rect id="i" class="c" style="fill: #00f"/><rect id="k" opacity="0.25"/></svg>
        """)
        let found = shapes(in: document.root)
        #expect(found.first?.paint.fill == color("#f00"))
        // An `!important` declaration in a keyframe is ignored, so 0% falls back to the resting value.
        let keyframes = found.last?.node.animation?.tracks.first?.keyframes ?? []
        #expect(keyframes.compactMap { keyframe -> CGFloat? in
            guard case let .number(value) = keyframe.value else { return nil }
            return value
        } == [0.25, 1])
    }

    @Test func paintOpacityInheritsOnItsOwn() throws {
        let document = try parse("""
        <svg viewBox="0 0 1 1"><g fill-opacity="0.5" stroke="#000" stroke-opacity="0.5">
        <rect fill="#f00"/><rect fill-opacity="0.5" stroke="#fff"/></g></svg>
        """)
        let paints = shapes(in: document.root).map(\.paint)
        // A child changing its color keeps the inherited opacity, and repeating it doesn't square it.
        #expect(paints.map(\.resolvedFill?.alpha) == [0.5, 0.5])
        #expect(paints.map(\.resolvedStroke?.alpha) == [0.5, 0.5])
    }

    @Test func rootPropertiesApply() throws {
        let document = try parse(#"<svg viewBox="0 0 1 1" opacity="0.5" id="root"><rect/></svg>"#)
        #expect(document.root.opacity == 0.5)
        #expect(document.root.id == "root")
        let hidden = try parse(#"<svg viewBox="0 0 1 1" display="none"><rect/></svg>"#)
        guard case let .group(children) = hidden.root.content else {
            Issue.record("Expected a group")
            return
        }
        #expect(children.isEmpty)
    }

    @Test func maskContentInheritsFromTheMask() throws {
        let document = try parse("""
        <svg viewBox="0 0 10 10"><g fill="#0f0"><defs fill-opacity="0.5">
        <mask id="m" fill="#fff"><rect width="10" height="10"/></mask>
        <clipPath id="c" clip-rule="evenodd"><rect width="10" height="10"/></clipPath></defs></g></svg>
        """)
        let mask = try #require(document.masks["m"]?.children.first)
        guard case let .shape(_, maskPaint) = mask.content else {
            Issue.record("Expected a shape")
            return
        }
        #expect(maskPaint.fill == color("#fff"))
        #expect(maskPaint.fillOpacity == 0.5)
        let clip = try #require(document.masks["c"]?.children.first)
        guard case let .shape(_, clipPaint) = clip.content else {
            Issue.record("Expected a shape")
            return
        }
        #expect(clipPaint.clipRuleEvenOdd)
        #expect(!clipPaint.fillRuleEvenOdd)
    }

    @Test func restingValuesUseTheKeyframesFunctions() throws {
        let document = try parse("""
        <svg viewBox="0 0 1 1"><style>
        #a {animation: t 1s} #b {animation: t 1s infinite} #c {animation: f 1s}
        @keyframes t {0% {transform: translate(1px, 1px)} 100% {transform: translate(2px, 2px)}}
        @keyframes f {0% {fill: #fff} 100% {fill: #000}}
        </style><rect id="a"/><rect id="b" transform="rotate(5)"/><rect id="c" fill="none"/></svg>
        """)
        let tracks = shapes(in: document.root).map { $0.node.animation?.tracks.first }
        // No transform of its own: the identity, written with the keyframes' functions.
        guard case let .transform(identity)? = tracks[0]?.resting else {
            Issue.record("Expected a resting transform")
            return
        }
        #expect(identity == [.translate(0, 0)])
        // A rotation can't be written as a translation; that's fine while the animation never ends.
        #expect(tracks[1]?.resting == nil)
        // No fill shows as a transparent one.
        guard case let .color(transparent)? = tracks[2]?.resting else {
            Issue.record("Expected a resting color")
            return
        }
        #expect(transparent.alpha == 0)
    }

    // MARK: - Rejected input

    @Test(arguments: [
        ("<g/>", "root that isn't <svg>"),
        (#"<svg viewBox="0 0 0 10"/>"#, "empty viewBox"),
        (#"<svg width="10"/>"#, "no size"),
        ("<svg", "malformed XML"),
        (#"<svg viewBox="0 0 1 1"><style>#a {animation: nope 1s}</style><rect id="a"/></svg>"#, "missing keyframes"),
        (#"<svg viewBox="0 0 1 1"><path d="M0,0Z 5"/></svg>"#, "number after closepath"),
        (#"<svg viewBox="0 0 1 1"><path d="M0,0 A1,1 0 2 0 5,5"/></svg>"#, "bad arc flag"),
        (#"<svg viewBox="0 0 1 1"><style>#a</style></svg>"#, "rule without a block"),
        (#"<svg viewBox="0 0 1 1"><style>@keyframes k { 0% opacity: 1 }</style></svg>"#, "malformed keyframes"),
        (#"<svg viewBox="0 0 1 1"><style>@keyframes k { half {opacity: 1} }</style></svg>"#, "bad keyframe selector"),
        (#"<svg viewBox="0 0 1 1"><style>#a { fill: red</style></svg>"#, "unbalanced braces"),
        (#"<svg viewBox="0 0 1 1"><rect opacity="abc"/></svg>"#, "bad number"),
        (##"<svg viewBox="0 0 1 1"><rect fill="#12345"/></svg>"##, "bad hex length"),
        (##"<svg viewBox="0 0 1 1"><rect fill="#zzzzzz"/></svg>"##, "bad hex digits"),
        (#"<svg viewBox="0 0 1 1"><rect fill="rgb(1,2"/></svg>"#, "unclosed rgb()"),
        (#"<svg viewBox="0 0 1 1"><rect fill="rgb(1,2)"/></svg>"#, "rgb() with two channels"),
        (#"<svg viewBox="0 0 1 1"><rect transform="translate(1"/></svg>"#, "unclosed transform"),
        (#"<svg viewBox="0 0 1 1"><rect style="transform: rotate(45)"/></svg>"#, "angle without a unit"),
        (
            #"<svg viewBox="0 0 1 1"><rect style="animation-timing-function: cubic-bezier(1, 2)"/></svg>"#,
            "short Bézier"
        ),
        (#"<svg viewBox="0 0 1 1"><rect style="animation-direction: sideways"/></svg>"#, "bad direction"),
        (#"<svg viewBox="0 0 1 1"><rect style="animation-fill-mode: sometimes"/></svg>"#, "bad fill mode"),
    ])
    func invalidInputThrows(svg: String, reason: String) {
        #expect(throws: SVGParser.Error.self, Comment(rawValue: reason)) { try parse(svg) }
    }

    @Test(arguments: [
        (#"<svg viewBox="0 0 1 1"><rect visibility="hidden"/></svg>"#, "visibility"),
        (#"<svg viewBox="0 0 1 1"><rect mask="url(x)"/></svg>"#, "mask reference"),
        (#"<svg viewBox="0 0 1 1"><rect stroke-linejoin="arcs"/></svg>"#, "stroke-linejoin"),
        (#"<svg viewBox="0 0 1 1"><rect fill="currentColor"/></svg>"#, "currentColor"),
        (#"<svg viewBox="0 0 1 1"><rect fill="url(#g)"/></svg>"#, "paint server"),
        (#"<svg viewBox="0 0 1 1"><rect fill="papayawhip"/></svg>"#, "named color"),
        (#"<svg viewBox="0 0 1 1"><rect width="10%"/></svg>"#, "percentage length"),
        (#"<svg viewBox="0 0 1 1"><rect transform="perspective(1)"/></svg>"#, "transform function"),
        (#"<svg viewBox="0 0 1 1"><rect style="transform: matrix(1,0,0,1,0,0)"/></svg>"#, "CSS matrix"),
        (#"<svg viewBox="0 0 1 1"><style>@media all {}</style></svg>"#, "@media"),
        (#"<svg viewBox="0 0 1 1"><mask id="m" maskContentUnits="objectBoundingBox"/></svg>"#, "mask units"),
        (#"<svg viewBox="0 0 1 1"><clipPath id="c" clipPathUnits="objectBoundingBox"/></svg>"#, "clip units"),
        (#"<svg viewBox="0 0 1 1"><mask id="m" transform="scale(2)"/></svg>"#, "mask transform"),
        (#"<svg viewBox="0 0 1 1"><mask id="m" mask-type="blue"/></svg>"#, "mask-type"),
        (#"<svg viewBox="0 0 1 1"><rect style="animation: s 1s paused"/></svg>"#, "paused shorthand"),
        (#"<svg viewBox="0 0 1 1"><rect style="animation-play-state: paused"/></svg>"#, "paused longhand"),
        (#"<svg viewBox="0 0 1 1"><rect style="animation-composition: add"/></svg>"#, "animation-composition"),
        (#"<svg viewBox="0 0 1 1"><rect style="animation-name: a, b"/></svg>"#, "two animation names"),
        (#"<svg viewBox="0 0 1 1"><rect style="animation-timing-function: steps(2)"/></svg>"#, "steps longhand"),
        (
            """
            <svg viewBox="0 0 1 1"><style>#a {animation: s 1s 1s infinite}
            @keyframes s {0% {transform: scale(1)} 100% {transform: scale(2)}}</style>
            <rect id="a" transform="matrix(1 0 0 1 0 0)"/></svg>
            """,
            "matrix transform shown before a delay"
        ),
        (
            """
            <svg viewBox="0 0 1 1"><style>#a {animation: s 1s}
            @keyframes s {0% {transform: scale(1)} 100% {transform: scale(2)}}</style>
            <rect id="a" transform="skewX(10)"/></svg>
            """,
            "matrix transform shown after a finite animation"
        ),
        (
            """
            <svg viewBox="0 0 10 10"><mask id="m"><rect width="10" height="10" fill="#fff"/>
            <circle cx="5" cy="5" r="2" fill="#000"/></mask></svg>
            """,
            "black shape over white in a luminance mask"
        ),
        (
            """
            <svg viewBox="0 0 10 10"><mask id="m"><rect width="10" height="10" fill="#888" stroke="#fff"/></mask></svg>
            """,
            "fill and stroke on one luminance mask shape"
        ),
        (
            """
            <svg viewBox="0 0 1 1"><style>#a {animation: s 1s}
            @keyframes s {50% {transform: scale(2)}}</style><rect id="a" transform="matrix(1 0 0 1 0 0)"/></svg>
            """,
            "keyframes that need a matrix resting transform"
        ),
        (
            """
            <svg viewBox="0 0 1 1"><style>#a {animation: s 1s}
            @keyframes s {50% {fill: #fff}}</style><rect id="a" fill="none"/></svg>
            """,
            "fill animation from none"
        ),
        (
            """
            <svg viewBox="0 0 1 1"><style>#a {animation: s 1s}
            @keyframes s {0% {fill: #fff} 100% {fill: none}}</style><rect id="a"/></svg>
            """,
            "fill animation to none"
        ),
        (
            """
            <svg viewBox="0 0 1 1"><style>#a {animation: s 1s}
            @keyframes s {0% {fill: #fff} 100% {fill: #000}}</style><g id="a"/></svg>
            """,
            "fill animation on a group"
        ),
    ])
    func unsupportedInputThrows(svg: String, feature: String) {
        #expect(Comment(rawValue: feature)) {
            try parse(svg)
        } throws: { error in
            guard case .unsupported = error as? SVGParser.Error else { return false }
            return true
        }
    }

    @Test func errorsDescribeThemselves() {
        #expect(SVGParser.Error.unsupported("x").description == "Unsupported SVG feature: x")
        #expect(SVGParser.Error.invalid("y").description == "Invalid SVG: y")
    }

    // MARK: - Helpers

    private func color(_ value: String) -> CGColor? {
        try? SVGValueParser.color(value)
    }

    private func parse(_ svg: String) throws -> SVGDocument {
        try SVGParser.parse(data: Data(svg.utf8))
    }

    private func animation(rule: String, keyframes: String) throws -> SVGAnimation {
        let document = try parse("""
        <svg viewBox="0 0 1 1"><style>#a {\(rule)} @keyframes s {\(keyframes)}</style><rect id="a"/></svg>
        """)
        return try #require(shapes(in: document.root).first?.node.animation)
    }

    private func shapes(in node: SVGNode) -> [(node: SVGNode, path: CGPath, paint: SVGPaint)] {
        switch node.content {
        case let .group(children):
            children.flatMap(shapes)
        case let .shape(path, paint):
            [(node, path, paint)]
        }
    }
}
