import SwiftUI

/// Cards side by side in columns of one width, each as tall as the tallest of its row: the CSS
/// grid of the frontend's `hui-grid-card`, and with a column per card its `hui-horizontal-stack-card`.
struct DashboardCardGrid: Layout {
    /// How many columns there are, or `nil` for one per card.
    var columns: Int?
    /// Whether every row has the same height, and none is less tall than its cards are wide.
    var isSquare = false
    var spacing: CGFloat = DesignSystem.Spaces.one

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? idealWidth(subviews)
        let heights = rowHeights(width: width, subviews: subviews)
        return CGSize(
            width: width,
            height: heights.reduce(0, +) + spacing * CGFloat(max(heights.count - 1, 0))
        )
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let count = columnCount(subviews.count)
        let width = columnWidth(in: bounds.width, columns: count)
        var top = bounds.minY
        for (row, height) in rowHeights(width: bounds.width, subviews: subviews).enumerated() {
            for (column, subview) in subviews.dropFirst(row * count).prefix(count).enumerated() {
                subview.place(
                    at: CGPoint(x: bounds.minX + CGFloat(column) * (width + spacing), y: top),
                    proposal: ProposedViewSize(width: width, height: height)
                )
            }
            top += height + spacing
        }
    }

    func columnCount(_ cards: Int) -> Int {
        max(columns ?? cards, 1)
    }

    func columnWidth(in width: CGFloat, columns: Int) -> CGFloat {
        max((width - spacing * CGFloat(columns - 1)) / CGFloat(columns), 0)
    }

    /// The height of each row, from how tall its cards are.
    func rowHeights(cards: [CGFloat], columns: Int, columnWidth: CGFloat) -> [CGFloat] {
        let rows = stride(from: 0, to: cards.count, by: columns).map { start in
            cards[start ..< min(start + columns, cards.count)].max() ?? 0
        }
        guard isSquare else {
            return rows
        }
        return rows.map { _ in max(columnWidth, rows.max() ?? 0) }
    }

    private func rowHeights(width: CGFloat, subviews: Subviews) -> [CGFloat] {
        let count = columnCount(subviews.count)
        let columnWidth = columnWidth(in: width, columns: count)
        let cards = subviews.map { $0.sizeThatFits(ProposedViewSize(width: columnWidth, height: nil)).height }
        return rowHeights(cards: cards, columns: count, columnWidth: columnWidth)
    }

    private func idealWidth(_ subviews: Subviews) -> CGFloat {
        let count = columnCount(subviews.count)
        let widest = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        return widest * CGFloat(count) + spacing * CGFloat(count - 1)
    }
}
