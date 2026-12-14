import CoreGraphics
import Foundation

enum SVGAnimatedValue {
    case transform([SVGTransformFunction])
    case number(CGFloat)
    case color(CGColor)
}
