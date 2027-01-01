#if os(tvOS)
import SwiftUI

/// Puts the elements of a `picture-elements` card where their style says, kept whole on the picture:
/// one at its very edge would otherwise be cut, being larger here than in a browser.
struct TVPictureElementsLayout: Layout {
    struct Style: LayoutValueKey {
        static let defaultValue = PictureElementStyle([:])
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews _: Subviews, cache _: inout Void) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout Void) {
        for subview in subviews {
            let style = subview[Style.self]
            let proposal = ProposedViewSize(width: style.width.map { Self.length($0, of: bounds.width) }, height: nil)
            let size = subview.sizeThatFits(proposal)
            let origin = Self.origin(of: size, style: style, in: bounds.size)
            subview.place(at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y), proposal: proposal)
        }
    }

    /// Where the top left corner of an element goes.
    static func origin(of size: CGSize, style: PictureElementStyle, in picture: CGSize) -> CGPoint {
        let x = (style.left.map { length($0, of: picture.width) } ?? 0) - size.width * style.anchorX
        let y = (style.top.map { length($0, of: picture.height) } ?? 0) - size.height * style.anchorY
        return CGPoint(
            x: min(max(x, 0), max(picture.width - size.width, 0)),
            y: min(max(y, 0), max(picture.height - size.height, 0))
        )
    }

    static func length(_ length: PictureElementLength, of side: CGFloat) -> CGFloat {
        switch length {
        case let .fraction(fraction): side * fraction
        case let .points(points): points * TVDashboardMetrics.pointsPerPixel
        }
    }
}
#endif
