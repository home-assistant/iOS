import CoreGraphics
import Foundation

/// An animated SVG reduced to what `SVGLayerRenderer` can draw with Core Animation.
///
/// `SVGParser` produces it from the subset of SVG that SVGator's CSS export uses for logo
/// animations: shapes, groups, transforms, solid paint, masks and clip paths, animated with CSS
/// `@keyframes` on `transform`, `opacity`, `fill` and `stroke-dashoffset`. Anything outside that
/// subset makes the parse throw `SVGParser.Error.unsupported`, so a new asset either renders the way
/// WebKit would or fails its tests: it never renders wrong without saying so.
struct SVGDocument {
    /// The `viewBox` of the root `<svg>`: the user-space rectangle that is fitted into the view.
    var viewBox: CGRect
    var root: SVGNode
    /// Masks and clip paths by id, referenced from `SVGNode.maskID` / `SVGNode.clipPathID`.
    var masks: [String: SVGMask]
}

struct SVGNode {
    enum Content {
        case group([SVGNode])
        case shape(CGPath, SVGPaint)
    }

    var id: String?
    var content: Content
    /// The element's own `transform`, mapping its user space into its parent's.
    var transform: CGAffineTransform = .identity
    var opacity: CGFloat = 1
    var maskID: String?
    var clipPathID: String?
    var animation: SVGAnimation?
}

/// Resolved paint of a shape, after inheritance from its ancestors.
struct SVGPaint: Equatable {
    var fill: CGColor? = CGColor(red: 0, green: 0, blue: 0, alpha: 1)
    var fillRuleEvenOdd = false
    var stroke: CGColor?
    var strokeWidth: CGFloat = 1
    var lineCap: SVGLineCap = .butt
    var lineJoin: SVGLineJoin = .miter
    var miterLimit: CGFloat = 4
    var dashArray: [CGFloat] = []
    var dashOffset: CGFloat = 0
}

enum SVGLineCap: String {
    case butt, round, square
}

enum SVGLineJoin: String {
    case miter, round, bevel
}

struct SVGMask {
    enum Kind {
        /// `<mask>` with `mask-type: luminance` (the default): the content's luminance is the mask.
        case luminance
        /// `<mask>` with `mask-type: alpha`: the content's alpha is the mask.
        case alpha
        /// `<clipPath>`: the content's geometry is the mask, whatever its paint.
        case clip
    }

    var kind: Kind
    var children: [SVGNode]
}

/// One CSS animation (`animation` shorthand plus its `@keyframes`) attached to an element.
struct SVGAnimation {
    enum Direction: String {
        case normal, reverse, alternate
        case alternateReverse = "alternate-reverse"
    }

    enum FillMode: String {
        case none, forwards, backwards, both
    }

    var duration: TimeInterval
    var delay: TimeInterval
    /// `.infinity` for `infinite`.
    var iterationCount: Double
    var direction: Direction
    var fillMode: FillMode
    /// One track per animated property, each with its keyframes sorted by offset and covering 0...1.
    var tracks: [SVGAnimationTrack]
}

struct SVGAnimationTrack {
    var property: SVGAnimatedProperty
    var keyframes: [SVGKeyframe]
}

enum SVGAnimatedProperty: Hashable {
    case transform
    case opacity
    case fill
    case strokeDashOffset
}

struct SVGKeyframe {
    /// Position in the iteration, 0...1.
    var offset: Double
    var value: SVGAnimatedValue
    /// Easing from this keyframe to the next one.
    var timing: SVGTimingFunction
}

enum SVGAnimatedValue {
    case transform([SVGTransformFunction])
    case number(CGFloat)
    case color(CGColor)
}

/// A CSS transform function as it appears in a keyframe. Kept as a list rather than a matrix
/// because CSS interpolates each function separately (a rotation stays a rotation mid-way), and so
/// does the renderer.
enum SVGTransformFunction: Equatable {
    case translate(CGFloat, CGFloat)
    case scale(CGFloat, CGFloat)
    /// Degrees, clockwise in SVG's y-down space.
    case rotate(CGFloat)

    var kind: Int {
        switch self {
        case .translate: 0
        case .scale: 1
        case .rotate: 2
        }
    }

    var affineTransform: CGAffineTransform {
        switch self {
        case let .translate(x, y): CGAffineTransform(translationX: x, y: y)
        case let .scale(x, y): CGAffineTransform(scaleX: x, y: y)
        case let .rotate(degrees): CGAffineTransform(rotationAngle: degrees * .pi / 180)
        }
    }
}

/// CSS easing functions, all expressible as cubic Béziers. `steps()` is not supported.
struct SVGTimingFunction: Equatable {
    var x1: Double
    var y1: Double
    var x2: Double
    var y2: Double

    static let linear = SVGTimingFunction(x1: 0, y1: 0, x2: 1, y2: 1)
    static let ease = SVGTimingFunction(x1: 0.25, y1: 0.1, x2: 0.25, y2: 1)
    static let easeIn = SVGTimingFunction(x1: 0.42, y1: 0, x2: 1, y2: 1)
    static let easeOut = SVGTimingFunction(x1: 0, y1: 0, x2: 0.58, y2: 1)
    static let easeInOut = SVGTimingFunction(x1: 0.42, y1: 0, x2: 0.58, y2: 1)

    /// The same curve played backwards, as CSS does for `reverse` iterations.
    var reversed: SVGTimingFunction {
        SVGTimingFunction(x1: 1 - x2, y1: 1 - y2, x2: 1 - x1, y2: 1 - y1)
    }
}
