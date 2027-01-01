import SwiftUI

/// The room a card's dial has: a square as wide as the card, up to the size of the dial and the
/// space around it. The frontend's `.container` in `hui-thermostat-card`.
struct DashboardDialSquare: Layout {
    /// The frontend's dial, and the space it keeps on every side.
    static let dial: CGFloat = 320
    static let space = DesignSystem.Spaces.one

    /// How wide the dial is in a room of a size.
    static func diameter(in size: CGSize) -> CGFloat {
        max(0, min(dial, min(size.width, size.height) - 2 * space))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let largest = Self.dial + 2 * Self.space
        let side = min(largest, proposal.width ?? largest)
        return CGSize(width: side, height: side)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews {
            subview.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
        }
    }
}
