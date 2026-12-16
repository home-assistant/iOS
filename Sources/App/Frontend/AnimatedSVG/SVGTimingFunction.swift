import CoreGraphics
import Foundation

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
