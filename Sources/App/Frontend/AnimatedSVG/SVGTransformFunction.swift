import CoreGraphics
import Foundation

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

    /// The same kind of function, doing nothing.
    var identity: SVGTransformFunction {
        switch self {
        case .translate: .translate(0, 0)
        case .scale: .scale(1, 1)
        case .rotate: .rotate(0)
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
