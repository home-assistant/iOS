import CoreGraphics
import Foundation

/// Resolved paint of a shape, after inheritance from its ancestors. Opacities are kept apart from
/// the colors because each property inherits on its own: a child can change its fill color and keep
/// the fill opacity it inherited.
struct SVGPaint: Equatable {
    var fill: CGColor? = CGColor(red: 0, green: 0, blue: 0, alpha: 1)
    var fillOpacity: CGFloat = 1
    var fillRuleEvenOdd = false
    /// `clip-rule`: the fill rule for the shape's geometry when it is inside a `<clipPath>`.
    var clipRuleEvenOdd = false
    var stroke: CGColor?
    var strokeOpacity: CGFloat = 1
    var strokeWidth: CGFloat = 1
    var lineCap: SVGLineCap = .butt
    var lineJoin: SVGLineJoin = .miter
    var miterLimit: CGFloat = 4
    var dashArray: [CGFloat] = []
    var dashOffset: CGFloat = 0

    /// The fill as drawn, with its opacity applied.
    var resolvedFill: CGColor? { fill.map { Self.color($0, opacity: fillOpacity) } }

    /// The stroke as drawn, with its opacity applied.
    var resolvedStroke: CGColor? { stroke.map { Self.color($0, opacity: strokeOpacity) } }

    static func color(_ color: CGColor, opacity: CGFloat) -> CGColor {
        color.copy(alpha: color.alpha * opacity) ?? color
    }
}
