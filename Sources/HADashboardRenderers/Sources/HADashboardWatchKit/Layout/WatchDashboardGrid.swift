#if os(watchOS)
import SwiftUI

/// Lays cards out in two columns: each takes one or both, and starts a new row when it doesn't fit.
struct WatchDashboardGrid: Layout {
    struct Span: LayoutValueKey {
        static let defaultValue = WatchDashboardMetrics.columns
    }

    var spacing = WatchDashboardMetrics.cardSpacing

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        let rows = rows(of: subviews, width: width)
        let height = rows.reduce(0) { $0 + $1.height } + spacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(of: subviews, width: bounds.width) {
            var column = 0
            for index in row.indices {
                let span = span(of: subviews[index])
                subviews[index].place(
                    at: CGPoint(x: bounds.minX + CGFloat(column) * (width(of: 1, in: bounds.width) + spacing), y: y),
                    // The tiles beside one another are as tall as the tallest.
                    proposal: ProposedViewSize(width: width(of: span, in: bounds.width), height: row.height)
                )
                column += span
            }
            y += row.height + spacing
        }
    }

    private struct Row {
        var indices: [Int] = []
        var height: CGFloat = 0
    }

    private func rows(of subviews: Subviews, width: CGFloat) -> [Row] {
        // A card with nothing to show, hidden by a condition, takes no room and leaves no gap.
        let heights = subviews
            .map { $0.sizeThatFits(.init(width: self.width(of: span(of: $0), in: width), height: nil)).height }
        let shown = subviews.indices.filter { heights[$0] > 0 }
        return Self.rows(spans: shown.map { span(of: subviews[$0]) }).map { row in
            let indices = row.map { shown[$0] }
            return Row(indices: indices, height: indices.map { heights[$0] }.max() ?? 0)
        }
    }

    /// Which items share each row, by their spans.
    static func rows(spans: [Int], columns: Int = WatchDashboardMetrics.columns) -> [[Int]] {
        var rows: [[Int]] = []
        var free = 0
        for (index, span) in spans.enumerated() {
            if span > free {
                rows.append([])
                free = columns
            }
            rows[rows.count - 1].append(index)
            free -= span
        }
        return rows
    }

    private func span(of subview: LayoutSubview) -> Int {
        min(max(subview[Span.self], 1), WatchDashboardMetrics.columns)
    }

    private func width(of span: Int, in total: CGFloat) -> CGFloat {
        let column = (total - spacing * CGFloat(WatchDashboardMetrics.columns - 1)) /
            CGFloat(WatchDashboardMetrics.columns)
        return max(0, column * CGFloat(span) + spacing * CGFloat(span - 1))
    }
}
#endif
