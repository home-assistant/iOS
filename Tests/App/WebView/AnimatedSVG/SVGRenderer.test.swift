import Foundation
@testable import HomeAssistant
import QuartzCore
import SwiftUI
import Testing
import UIKit

/// How `SVGLayerRenderer` maps what the loading logo doesn't use onto Core Animation.
@MainActor
struct SVGRendererTests {
    @Test func transformFunctionsAndOpacityAnimateSeparately() throws {
        let rendered = try render("""
        <svg viewBox="0 0 10 10"><style>
        #a {animation: s 2s ease-in 3 reverse both}
        @keyframes s {
        0% {opacity: 0; transform: translate(1px, 2px) rotate(0deg) scale(1)}
        100% {opacity: 1; transform: translate(3px, 4px) rotate(90deg) scale(2, 3)}
        }</style><g id="a"><rect width="1" height="1"/></g></svg>
        """)
        let byKeyPath = Dictionary(uniqueKeysWithValues: rendered.animations.map {
            ($0.animation.keyPath ?? "", $0.animation)
        })
        #expect(Set(byKeyPath.keys) == [
            "opacity", "transform.translation", "transform.rotation.z", "transform.scale.x", "transform.scale.y",
        ])
        let opacity = try #require(byKeyPath["opacity"])
        // Reversed: played from the last keyframe, with the easing mirrored.
        #expect(opacity.values as? [NSNumber] == [1, 0])
        #expect(opacity.keyTimes == [0, 1])
        #expect(opacity.timingFunctions?.first.map(Self.controlPoints) == [0, 0, 58, 100])
        #expect(opacity.duration == 2)
        #expect(opacity.repeatCount == 3)
        #expect(opacity.fillMode == .both)
        #expect(!opacity.autoreverses)
        let rotation = try #require(byKeyPath["transform.rotation.z"]?.values as? [NSNumber])
        #expect(rotation.map(\.doubleValue) == [Double.pi / 2, 0])
        #expect(byKeyPath["transform.scale.y"]?.values as? [NSNumber] == [3, 1])
        #expect(byKeyPath["transform.translation"]?.values as? [NSValue] == [
            NSValue(cgSize: CGSize(width: 3, height: 4)), NSValue(cgSize: CGSize(width: 1, height: 2)),
        ])
    }

    @Test func directionsAndFillModes() throws {
        let rendered = try render("""
        <svg viewBox="0 0 10 10"><style>
        #a {animation: s 1s 4 alternate forwards}
        #b {animation: s 1s infinite alternate-reverse backwards}
        #c {animation: s 1s}
        @keyframes s {0% {opacity: 0} 100% {opacity: 1}}
        </style><rect id="a"/><rect id="b"/><rect id="c"/></svg>
        """)
        let animations = rendered.animations.map(\.animation)
        #expect(animations.map(\.autoreverses) == [true, true, false])
        #expect(animations.map(\.repeatCount) == [2, .infinity, 1])
        #expect(animations.map(\.fillMode) == [.forwards, .backwards, .removed])
        #expect(animations.map { $0.values as? [NSNumber] } == [[0, 1], [1, 0], [0, 1]])
    }

    @Test func paintAnimationsRunOnTheShapeLayer() throws {
        let rendered = try render("""
        <svg viewBox="0 0 10 10"><style>
        #a {animation: s 1s infinite}
        @keyframes s {0% {fill: #000; stroke-dashoffset: 0; opacity: 1} 100% {fill: #fff; stroke-dashoffset: 5; opacity: 0}}
        </style><path id="a" d="M0,0L5,5" stroke="#000" stroke-dasharray="2"/></svg>
        """)
        let byKeyPath = Dictionary(uniqueKeysWithValues: rendered.animations.map {
            ($0.animation.keyPath ?? "", $0)
        })
        #expect(Set(byKeyPath.keys) == ["fillColor", "lineDashPhase", "opacity"])
        let shape = try #require(byKeyPath["fillColor"]?.layer as? CAShapeLayer)
        #expect(byKeyPath["lineDashPhase"]?.layer === shape)
        #expect(shape.lineDashPattern == [2, 2])
        #expect(byKeyPath["lineDashPhase"]?.animation.values as? [NSNumber] == [0, 5])
        let white = try SVGValueParser.color("#fff")
        #expect((byKeyPath["fillColor"]?.animation.values?.last).map { $0 as! CGColor } == white)
    }

    @Test func lineStylesMapToShapeLayers() throws {
        let rendered = try render("""
        <svg viewBox="0 0 10 10">
        <path d="M0,0L5,5" stroke="#000"/>
        <path d="M0,0L5,5" stroke="#000" stroke-linecap="round" stroke-linejoin="round"/>
        <path d="M0,0L5,5" stroke="#000" stroke-linecap="square" stroke-linejoin="bevel"/>
        </svg>
        """)
        let layers = shapeLayers(in: rendered.rootLayer)
        #expect(layers.map(\.lineCap) == [.butt, .round, .square])
        #expect(layers.map(\.lineJoin) == [.miter, .round, .bevel])
    }

    @Test func masksAndClipPathsBecomeLayerMasks() throws {
        let rendered = try render("""
        <svg viewBox="0 0 20 20"><style>
        #spin {animation: spin 1s infinite} @keyframes spin {0% {transform: rotate(0deg)} 100% {transform: rotate(90deg)}}
        #tint {animation: tint 1s infinite} @keyframes tint {0% {fill: #fff} 100% {fill: #000}}
        </style>
        <mask id="m"><g><rect width="4" height="4" fill="#fff"/></g><path d="M0,10L10,10" fill="none" stroke="#808080"/>
        <rect id="spin" width="2" height="2" fill="#fff"/><rect id="tint" x="5" width="2" height="2"/></mask>
        <clipPath id="c"><rect width="8" height="8" fill="#f00" stroke="#00f"/></clipPath>
        <rect width="20" height="20" fill="#18bcf2" mask="url(#m)" clip-path="url(#c)"/>
        </svg>
        """)
        let masked = allLayers(in: rendered.rootLayer).filter { $0.mask != nil }
        // The mask and the clip path each mask a layer of their own, one inside the other.
        #expect(masked.count == 2)
        #expect(masked[1].superlayer === masked[0])
        let mask = try #require(masked[0].mask)
        let maskShapes = shapeLayers(in: mask)
        // Luminance: white content is opaque, mid-gray content about half transparent.
        #expect((maskShapes.first?.fillColor?.alpha ?? 0) > 0.99)
        let grayStroke = try #require(maskShapes.first { $0.strokeColor != nil }?.strokeColor)
        #expect(grayStroke.alpha > 0.45 && grayStroke.alpha < 0.55)
        let clip = try #require(masked[1].mask)
        let clipShape = try #require(shapeLayers(in: clip).first)
        #expect(clipShape.fillColor == UIColor.white.cgColor)
        #expect(clipShape.strokeColor == nil)
        // The mask's extent covers its stroke and its rotating child.
        #expect(masked[0].bounds.contains(CGRect(x: 0, y: 0, width: 10, height: 10.5)))
        #expect(Set(rendered.animations.compactMap(\.animation.keyPath)) == ["transform.rotation.z", "fillColor"])
    }

    /// Outside the animation (after a finite one without a forwards fill, or with Reduce Motion on) a
    /// layer shows the element's own value, not the first keyframe.
    @Test func layersRestOnTheElementsOwnValues() throws {
        let rendered = try render("""
        <svg viewBox="0 0 10 10"><style>
        #a {animation: fade 1s} #b {animation: move 1s} #c {animation: tint 1s}
        @keyframes fade {0% {opacity: 0} 100% {opacity: 1}}
        @keyframes move {0% {transform: translate(1px, 2px)} 100% {transform: translate(3px, 4px)}}
        @keyframes tint {0% {fill: #fff} 100% {fill: #000}}
        </style><rect id="a" opacity="0.8"/><rect id="b"/><rect id="c" fill="#f00" fill-opacity="0.5"/></svg>
        """)
        let byKeyPath = Dictionary(uniqueKeysWithValues: rendered.animations.map {
            ($0.animation.keyPath ?? "", $0.layer)
        })
        #expect(byKeyPath["opacity"]?.opacity == 0.8)
        #expect(byKeyPath["transform.translation"].map { CATransform3DIsIdentity($0.transform) } == true)
        let tinted = try #require(byKeyPath["fillColor"] as? CAShapeLayer)
        let red = try SVGValueParser.color("#f00")
        #expect(tinted.fillColor == SVGPaint.color(red, opacity: 0.5))
    }

    @Test func rootOpacityAndClipRuleApply() throws {
        let rendered = try render("""
        <svg viewBox="0 0 10 10" opacity="0.5"><clipPath id="c" clip-rule="evenodd"><rect width="5" height="5"/></clipPath>
        <rect width="10" height="10" clip-rule="evenodd" clip-path="url(#c)"/></svg>
        """)
        #expect(rendered.rootLayer.sublayers?.first?.opacity == 0.5)
        let masked = try #require(allLayers(in: rendered.rootLayer).first { $0.mask != nil })
        let clip = try #require(masked.mask)
        #expect(shapeLayers(in: clip).first?.fillRule == .evenOdd)
        // `clip-rule` only applies inside a clip path.
        #expect(shapeLayers(in: rendered.rootLayer).first?.fillRule == .nonZero)
    }

    @Test func whiteOverOtherShapesIsAValidLuminanceMask() throws {
        let rendered = try render("""
        <svg viewBox="0 0 10 10"><mask id="m"><g transform="translate(1 1)"><rect width="8" height="8" fill="#888"/>
        <circle cx="4" cy="4" r="2" fill="#fff" stroke="#fff"/></g></mask><rect width="10" height="10" mask="url(#m)"/></svg>
        """)
        #expect(allLayers(in: rendered.rootLayer).contains { $0.mask != nil })
    }

    @Test func missingResourceRendersAnEmptyView() {
        let controller = UIHostingController(rootView: AnimatedSVGView(resourceName: "no-such-animated-svg"))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        window.rootViewController = controller
        window.isHidden = false
        controller.view.layoutIfNeeded()
        defer { window.isHidden = true }

        #expect(allViews(in: controller.view).contains { $0 is AnimatedSVGLayerView } == false)
    }

    // MARK: - Helpers

    private func render(_ svg: String) throws -> SVGLayerRenderer.Rendered {
        try SVGLayerRenderer.render(SVGParser.parse(data: Data(svg.utf8)))
    }

    private func allLayers(in layer: CALayer) -> [CALayer] {
        [layer] + (layer.sublayers ?? []).flatMap(allLayers)
    }

    private func shapeLayers(in layer: CALayer) -> [CAShapeLayer] {
        allLayers(in: layer).compactMap { $0 as? CAShapeLayer }
    }

    private func allViews(in view: UIView) -> [UIView] {
        [view] + view.subviews.flatMap(allViews)
    }

    /// x1, y1, x2, y2, in hundredths.
    private static func controlPoints(_ function: CAMediaTimingFunction) -> [Float] {
        [1, 2].flatMap { index -> [Float] in
            var point: [Float] = [0, 0]
            function.getControlPoint(at: index, values: &point)
            return point.map { ($0 * 100).rounded() }
        }
    }
}
