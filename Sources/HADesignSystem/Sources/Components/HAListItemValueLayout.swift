#if !os(watchOS)
import SwiftUI

/// A label and its value side by side: the value takes what it needs up to a share of the row,
/// and the label the rest. What `flex: 1` on the label and `max-width: 60%` on the value do in
/// the frontend's `ha-list-item-value`.
struct HAListItemValueLayout: Layout {
    var spacing: CGFloat = DesignSystem.Spaces.oneAndHalf
    var valueWidthFraction: CGFloat = 0.6

    private func sizes(
        _ subviews: Subviews,
        width: CGFloat
    ) -> (label: CGSize, value: CGSize) {
        guard subviews.count == 2 else {
            return (.zero, .zero)
        }
        let value = subviews[1].sizeThatFits(ProposedViewSize(width: width * valueWidthFraction, height: nil))
        let label = subviews[0].sizeThatFits(
            ProposedViewSize(width: max(width - value.width - spacing, 0), height: nil)
        )
        return (label, value)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 320
        let sizes = sizes(subviews, width: width)
        return CGSize(width: width, height: max(sizes.label.height, sizes.value.height))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else {
            return
        }
        let sizes = sizes(subviews, width: bounds.width)
        subviews[0].place(
            at: CGPoint(x: bounds.minX, y: bounds.midY),
            anchor: .leading,
            proposal: ProposedViewSize(width: max(bounds.width - sizes.value.width - spacing, 0), height: nil)
        )
        subviews[1].place(
            at: CGPoint(x: bounds.maxX, y: bounds.midY),
            anchor: .trailing,
            proposal: ProposedViewSize(width: bounds.width * valueWidthFraction, height: nil)
        )
    }
}
#endif
