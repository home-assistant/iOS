import CoreGraphics
import Foundation

struct SVGAnimationTrack {
    var property: SVGAnimatedProperty
    var keyframes: [SVGKeyframe]
    /// The element's own value for the property, shown whenever the animation isn't applied; `nil`
    /// when it can't be expressed in the keyframes' terms (a matrix transform), which the parser only
    /// accepts for animations that are always applied.
    var resting: SVGAnimatedValue?
}
