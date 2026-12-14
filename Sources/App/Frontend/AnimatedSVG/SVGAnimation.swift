import CoreGraphics
import Foundation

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
