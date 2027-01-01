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
    /// The size the document asks to be drawn at: the root's `width` and `height`, and without
    /// them its `viewBox`'s.
    var size: CGSize
    /// Whether the view box is fitted whole into where the document is drawn, and centred there:
    /// what `preserveAspectRatio` asks for when it is left out, and the only way it is drawn.
    var fitsItsViewBoxWhole: Bool
    var root: SVGNode
    /// Masks and clip paths by id, referenced from `SVGNode.maskID` / `SVGNode.clipPathID`.
    var masks: [String: SVGMask]
}
