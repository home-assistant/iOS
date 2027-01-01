#if os(tvOS)
import SwiftUI

/// Cards in rows, each as many columns wide as it asks for: the frontend's section grid, on the
/// whole width of the screen. A card that does not fit in what is left of a row starts the next.
struct TVDashboardGrid: Layout {
    struct Span: LayoutValueKey {
        static let defaultValue = TVDashboardMetrics.sectionColumns
    }

    var columns = TVDashboardMetrics.columns
    var spacing = TVDashboardMetrics.cardSpacing

    private struct Row {
        var items: [(index: Int, column: Int, span: Int)] = []
        var height: CGFloat = 0
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        let rows = rows(of: subviews, width: width)
        let height = rows.reduce(0) { $0 + $1.height } + spacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        var y = bounds.minY
        for row in rows(of: subviews, width: bounds.width) {
            for item in row.items {
                subviews[item.index].place(
                    at: CGPoint(x: bounds.minX + CGFloat(item.column) * (unit(bounds.width) + spacing), y: y),
                    proposal: ProposedViewSize(width: width(of: item.span, in: bounds.width), height: nil)
                )
            }
            y += row.height + spacing
        }
    }

    /// The width of one column.
    private func unit(_ width: CGFloat) -> CGFloat {
        max(0, (width - spacing * CGFloat(columns - 1)) / CGFloat(columns))
    }

    private func width(of span: Int, in width: CGFloat) -> CGFloat {
        unit(width) * CGFloat(span) + spacing * CGFloat(span - 1)
    }

    private func rows(of subviews: Subviews, width: CGFloat) -> [Row] {
        let spans = subviews.map { min(max($0[Span.self], 1), columns) }
        return Self.flow(spans: spans, columns: columns).map { items in
            var row = Row(items: items)
            row.height = items.map { item in
                subviews[item.index]
                    .sizeThatFits(ProposedViewSize(width: self.width(of: item.span, in: width), height: nil)).height
            }.max() ?? 0
            return row
        }
    }

    /// Which row and column each card goes in.
    static func flow(spans: [Int], columns: Int) -> [[(index: Int, column: Int, span: Int)]] {
        var rows: [[(index: Int, column: Int, span: Int)]] = []
        var column = columns
        for (index, span) in spans.enumerated() {
            if column + span > columns {
                rows.append([])
                column = 0
            }
            rows[rows.count - 1].append((index, column, span))
            column += span
        }
        return rows
    }
}
#endif
