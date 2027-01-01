import CoreGraphics

/// Where a masonry view puts its cards: the rules of the frontend's `hui-masonry-view`.
enum HADashboardMasonry {
    /// The widths another column starts at. The frontend counts on the window and takes one column
    /// off for an open sidebar; counting on the view's own width comes to the same.
    private static let breakpoints: [CGFloat] = [300, 600, 900, 1200]

    /// A column smaller than this takes the next card, whatever the others hold.
    private static let fillsFirstBelow = 5.0

    /// The widest a column is, on a narrow screen and on the others, with the margins around its cards.
    private static let narrowColumnWidth: CGFloat = 600
    private static let wideColumnWidth: CGFloat = 500

    /// How many columns fit, never more than there are cards.
    static func columnCount(width: CGFloat, cardCount: Int) -> Int {
        max(1, min(breakpoints.filter { width >= $0 }.count, cardCount))
    }

    static func maximumColumnWidth(width: CGFloat) -> CGFloat {
        width < breakpoints[1] ? narrowColumnWidth : wideColumnWidth
    }

    /// The cards of each column, as positions in `sizes`. Columns nothing fell in are left out.
    static func columns(sizes: [Double], count: Int) -> [[Int]] {
        var totals = Array(repeating: 0.0, count: max(1, count))
        var columns = Array(repeating: [Int](), count: totals.count)
        for (card, size) in sizes.enumerated() {
            let target = column(for: totals)
            totals[target] += size
            columns[target].append(card)
        }
        return columns.filter { !$0.isEmpty }
    }

    /// The first column that is still short, or else the shortest one.
    private static func column(for totals: [Double]) -> Int {
        var shortest = 0
        for index in totals.indices {
            if totals[index] < fillsFirstBelow {
                return index
            }
            if totals[index] < totals[shortest] {
                shortest = index
            }
        }
        return shortest
    }
}
