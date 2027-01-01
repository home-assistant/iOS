#if os(watchOS)
import SwiftUI

/// Lays readings out one after the other, and starts a new line when the next one doesn't fit.
struct WatchDashboardFlow: Layout {
    var spacing: CGFloat = 10
    var lineSpacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        let lines = lines(of: subviews, width: width)
        let height = lines.reduce(0) { $0 + $1.height } + lineSpacing * CGFloat(max(lines.count - 1, 0))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for line in lines(of: subviews, width: bounds.width) {
            var x = bounds.minX
            for item in line.items {
                subviews[item.index].place(
                    at: CGPoint(x: x, y: y + (line.height - item.size.height) / 2),
                    proposal: ProposedViewSize(item.size)
                )
                x += item.size.width + spacing
            }
            y += line.height + lineSpacing
        }
    }

    private struct Item {
        let index: Int
        let size: CGSize
    }

    private struct Line {
        let items: [Item]

        var height: CGFloat {
            items.map(\.size.height).max() ?? 0
        }
    }

    private func lines(of subviews: Subviews, width: CGFloat) -> [Line] {
        // A reading hidden by a condition takes no room and leaves no gap.
        let items = subviews.indices
            .map { Item(index: $0, size: subviews[$0].sizeThatFits(ProposedViewSize(width: width, height: nil))) }
            .filter { $0.size.width > 0 }
        return Self.lines(widths: items.map(\.size.width), in: width, spacing: spacing).map { line in
            Line(items: line.map { items[$0] })
        }
    }

    /// Which items share each line, by their widths.
    static func lines(widths: [CGFloat], in width: CGFloat, spacing: CGFloat) -> [[Int]] {
        var lines: [[Int]] = []
        var used: CGFloat = 0
        for (index, itemWidth) in widths.enumerated() {
            if lines.isEmpty || used + spacing + itemWidth > width {
                lines.append([index])
                used = itemWidth
            } else {
                lines[lines.count - 1].append(index)
                used += spacing + itemWidth
            }
        }
        return lines
    }
}
#endif
