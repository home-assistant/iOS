#if os(tvOS)
import SwiftUI

/// Things one after the other, going on to the next line when there is no more room.
struct TVFlowLayout: Layout {
    var spacing: CGFloat
    var lineSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let origins = Self.origins(
            of: sizes,
            width: proposal.width ?? .infinity,
            spacing: spacing,
            lineSpacing: lineSpacing
        )
        let height = zip(origins, sizes).map { $0.y + $1.height }.max() ?? 0
        let width = zip(origins, sizes).map { $0.x + $1.width }.max() ?? 0
        return CGSize(width: min(width, proposal.width ?? width), height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let origins = Self.origins(of: sizes, width: bounds.width, spacing: spacing, lineSpacing: lineSpacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(
                at: CGPoint(x: bounds.minX + origins[index].x, y: bounds.minY + origins[index].y),
                proposal: ProposedViewSize(width: min(sizes[index].width, bounds.width), height: nil)
            )
        }
    }

    static func origins(of sizes: [CGSize], width: CGFloat, spacing: CGFloat, lineSpacing: CGFloat) -> [CGPoint] {
        var x: CGFloat = 0, y: CGFloat = 0, lineHeight: CGFloat = 0
        return sizes.map { size in
            if x > 0, x + size.width > width {
                x = 0
                y += lineHeight + lineSpacing
                lineHeight = 0
            }
            defer {
                x += size.width + spacing
                lineHeight = max(lineHeight, size.height)
            }
            return CGPoint(x: x, y: y)
        }
    }
}
#endif
