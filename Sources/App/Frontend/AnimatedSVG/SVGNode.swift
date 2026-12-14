import CoreGraphics
import Foundation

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
