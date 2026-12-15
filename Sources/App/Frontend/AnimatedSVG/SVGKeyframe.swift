import CoreGraphics
import Foundation

struct SVGKeyframe {
    /// Position in the iteration, 0...1.
    var offset: Double
    var value: SVGAnimatedValue
    /// Easing from this keyframe to the next one.
    var timing: SVGTimingFunction
}
