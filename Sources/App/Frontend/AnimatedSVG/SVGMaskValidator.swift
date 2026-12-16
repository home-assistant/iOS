import CoreGraphics

/// The renderer draws a luminance mask as an alpha mask, turning each shape's luminance into its alpha
/// before the shapes are composited. That matches SVG, which composites first and converts after,
/// wherever shapes don't overlap or the shape on top is opaque white. Anywhere else the mask would
/// come out different from a browser's, so the parser rejects it.
enum SVGMaskValidator {
    private struct Leaf {
        var extent: CGRect
        var isOpaqueWhite: Bool
        var paintsTwice: Bool
    }

    static func checkLuminanceMask(_ mask: SVGMask) throws {
        let leaves = mask.children.flatMap { leaves(of: $0, opacity: 1, fades: false) }
        for (index, leaf) in leaves.enumerated() where !leaf.isOpaqueWhite {
            if leaf.paintsTwice {
                throw SVGParser.Error.unsupported("a luminance mask shape with both a fill and a stroke")
            }
            if leaves[..<index].contains(where: { $0.extent.intersects(leaf.extent) }) {
                throw SVGParser.Error.unsupported("overlapping shapes in a luminance mask")
            }
        }
    }

    /// The shapes under `node` in paint order, with their extents in its parent's user space.
    private static func leaves(of node: SVGNode, opacity: CGFloat, fades: Bool) -> [Leaf] {
        let opacity = opacity * node.opacity
        let fades = fades || node.animation?.tracks.contains { $0.property == .opacity || $0.property == .fill } == true
        switch node.content {
        case let .group(children):
            return children.flatMap { leaves(of: $0, opacity: opacity, fades: fades) }.map { leaf in
                var leaf = leaf
                leaf.extent = SVGBounds.transformedExtent(leaf.extent, by: node)
                return leaf
            }
        case let .shape(_, paint):
            let colors = [paint.resolvedFill, paint.resolvedStroke].compactMap { $0 }
            let isOpaqueWhite = !fades && opacity >= 1 && colors.allSatisfy {
                SVGValueParser.luminance(of: $0) * $0.alpha >= 0.999
            }
            return [Leaf(
                extent: SVGBounds.extent(of: node),
                isOpaqueWhite: isOpaqueWhite,
                paintsTwice: colors.count > 1
            )]
        }
    }
}
