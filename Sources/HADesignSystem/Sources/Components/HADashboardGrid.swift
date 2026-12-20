import SwiftUI

/// The grid a dashboard section lays its cards out on, and a dashboard view its sections. The
/// SwiftUI counterpart of the CSS grid in the frontend's `hui-grid-section` and `hui-sections-view`.
///
/// Children are placed in order, left to right and top to bottom, each taking the number of columns
/// and rows it asks for with `haDashboardGridCell(columns:rows:)`. A child that
/// does not fit in what is left of a row starts the next one. Nothing is moved back to fill a gap,
/// which is the CSS grid's default placement and what keeps cards in the order they were written.
public struct HADashboardGrid: Layout {
    private let columns: Int
    private let columnSpacing: CGFloat
    private let rowSpacing: CGFloat
    private let rowHeight: CGFloat

    /// - Parameters:
    ///   - columns: How many columns the grid has. A section has twelve for each column of the view
    ///     it spans.
    ///   - rowHeight: The height of one row, for a child that asks for a number of rows. A child
    ///     that asks for none is as tall as its content.
    public init(
        columns: Int = HADashboardGrid.sectionColumns,
        columnSpacing: CGFloat = DesignSystem.Spaces.one,
        rowSpacing: CGFloat = DesignSystem.Spaces.one,
        rowHeight: CGFloat = HADashboardGrid.sectionRowHeight
    ) {
        self.columns = max(1, columns)
        self.columnSpacing = columnSpacing
        self.rowSpacing = rowSpacing
        self.rowHeight = rowHeight
    }

    /// `--base-column-count`: the columns of a section that spans one column of its view.
    public static var sectionColumns: Int { 12 }
    /// `--row-height`: the height of a tile, which every other card is measured in.
    public static var sectionRowHeight: CGFloat { 56 }

    /// The width a layout falls back to when it is asked for its size with no width to fit.
    private static var unproposedWidth: CGFloat { 320 }

    public struct Cache {
        var width: CGFloat = -1
        var subviewCount = -1
        var frames: [CGRect] = []
        var height: CGFloat = 0
    }

    public func makeCache(subviews: Subviews) -> Cache {
        Cache()
    }

    public func updateCache(_ cache: inout Cache, subviews: Subviews) {
        cache = Cache()
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
        let width = proposal.width.map { $0.isFinite ? $0 : Self.unproposedWidth } ?? Self.unproposedWidth
        resolve(width: width, subviews: subviews, cache: &cache)
        return CGSize(width: width, height: cache.height)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
        resolve(width: bounds.width, subviews: subviews, cache: &cache)
        for (subview, frame) in zip(subviews, cache.frames) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                anchor: .topLeading,
                proposal: ProposedViewSize(width: frame.width, height: frame.height)
            )
        }
    }

    // MARK: - Placement

    private struct Placement {
        let row: Int
        let column: Int
        let columnSpan: Int
        let rowSpan: Int
        /// Whether the child asked for a number of rows, and so has a height of its own.
        let hasFixedRows: Bool
    }

    /// Where each row starts, and how tall the rows are together. A row where nothing is drawn
    /// (every child in it hidden) takes no room, nor the gap after it, as hidden cards and sections
    /// take none in the frontend's grid.
    private func offsets(
        of rowHeights: [CGFloat],
        placements: [Placement],
        measured: [CGFloat]
    ) -> (offsets: [CGFloat], height: CGFloat) {
        var isDrawn = [Bool](repeating: false, count: rowHeights.count)
        for (index, placement) in placements.enumerated() where placement.hasFixedRows || measured[index] > 0 {
            for row in placement.row ..< placement.row + placement.rowSpan {
                isDrawn[row] = true
            }
        }
        var offsets = [CGFloat](repeating: 0, count: rowHeights.count)
        var offset: CGFloat = 0
        var drawnRows = 0
        for row in rowHeights.indices {
            offsets[row] = offset
            guard isDrawn[row] else {
                continue
            }
            offset += rowHeights[row] + rowSpacing
            drawnRows += 1
        }
        return (offsets, drawnRows == 0 ? 0 : offset - rowSpacing)
    }

    private func resolve(width: CGFloat, subviews: Subviews, cache: inout Cache) {
        guard cache.width != width || cache.subviewCount != subviews.count else {
            return
        }
        let placements = place(subviews)
        let columnWidth = max(0, (width - CGFloat(columns - 1) * columnSpacing) / CGFloat(columns))
        func span(_ count: Int, of size: CGFloat, spacing: CGFloat) -> CGFloat {
            CGFloat(count) * size + CGFloat(count - 1) * spacing
        }

        // Each row is as tall as the tallest single-row child in it. A child that takes several
        // rows then stretches them, if they are not already tall enough to hold it.
        //
        // How it stretches them is CSS grid's rule for `grid-auto-rows: auto`. Children are taken
        // by how many rows they span, fewest first. A row something has already sized is at its
        // limit, so what a taller child is missing goes to the rows nothing has sized yet, in equal
        // parts, and only to all of its rows when every one has been. Children of the same span
        // are measured against the same rows and the largest share each row was asked for wins;
        // taking them one after the other instead lets each stretch a row the one before it
        // already made tall enough, and the rows drift apart.
        let rowCount = placements.map { $0.row + $0.rowSpan }.max() ?? 0
        var rowHeights = [CGFloat](repeating: 0, count: rowCount)
        var isSized = [Bool](repeating: false, count: rowCount)
        var measured = [CGFloat](repeating: 0, count: placements.count)
        for (index, placement) in placements.enumerated() {
            if placement.hasFixedRows {
                measured[index] = span(placement.rowSpan, of: rowHeight, spacing: rowSpacing)
            } else {
                let itemWidth = span(placement.columnSpan, of: columnWidth, spacing: columnSpacing)
                measured[index] = subviews[index].sizeThatFits(ProposedViewSize(width: itemWidth, height: nil)).height
            }
            if placement.rowSpan == 1 {
                rowHeights[placement.row] = max(rowHeights[placement.row], measured[index])
                isSized[placement.row] = true
            }
        }
        for rowSpan in Set(placements.map(\.rowSpan)).sorted() where rowSpan > 1 {
            var increases = [CGFloat](repeating: 0, count: rowCount)
            for (index, placement) in placements.enumerated() where placement.rowSpan == rowSpan {
                let rows = placement.row ..< placement.row + placement.rowSpan
                let current = rows.reduce(0) { $0 + rowHeights[$1] } + CGFloat(placement.rowSpan - 1) * rowSpacing
                let missing = measured[index] - current
                guard missing > 0 else {
                    continue
                }
                let unsized = rows.filter { !isSized[$0] }
                let growing = unsized.isEmpty ? Array(rows) : unsized
                for row in growing {
                    increases[row] = max(increases[row], missing / CGFloat(growing.count))
                }
            }
            for row in 0 ..< rowCount where increases[row] > 0 {
                rowHeights[row] += increases[row]
                isSized[row] = true
            }
        }

        let (rowOffsets, height) = offsets(of: rowHeights, placements: placements, measured: measured)

        cache.frames = placements.enumerated().map { index, placement in
            CGRect(
                x: CGFloat(placement.column) * (columnWidth + columnSpacing),
                y: rowOffsets[placement.row],
                width: span(placement.columnSpan, of: columnWidth, spacing: columnSpacing),
                height: measured[index]
            )
        }
        cache.height = height
        cache.width = width
        cache.subviewCount = subviews.count
    }

    /// Gives every child its cell, the way a CSS grid auto-places items in rows.
    private func place(_ subviews: Subviews) -> [Placement] {
        var occupied: [[Bool]] = []
        var cursor = (row: 0, column: 0)

        func isFree(row: Int, column: Int, columnSpan: Int, rowSpan: Int) -> Bool {
            for candidateRow in row ..< row + rowSpan where candidateRow < occupied.count {
                for candidateColumn in column ..< column + columnSpan where occupied[candidateRow][candidateColumn] {
                    return false
                }
            }
            return true
        }

        return subviews.map { subview in
            let cell = subview[CellKey.self]
            let columnSpan = min(max(1, cell.columns ?? columns), columns)
            let rowSpan = max(1, cell.rows ?? 1)

            var row = cursor.row
            var column = cursor.column
            while column + columnSpan > columns || !isFree(
                row: row,
                column: column,
                columnSpan: columnSpan,
                rowSpan: rowSpan
            ) {
                column += 1
                if column + columnSpan > columns {
                    column = 0
                    row += 1
                }
            }
            while occupied.count < row + rowSpan {
                occupied.append([Bool](repeating: false, count: columns))
            }
            for occupiedRow in row ..< row + rowSpan {
                for occupiedColumn in column ..< column + columnSpan {
                    occupied[occupiedRow][occupiedColumn] = true
                }
            }
            cursor = (row, column + columnSpan)
            return Placement(
                row: row,
                column: column,
                columnSpan: columnSpan,
                rowSpan: rowSpan,
                hasFixedRows: cell.rows != nil
            )
        }
    }

    // MARK: - Cell

    fileprivate struct Cell: Equatable {
        var columns: Int?
        var rows: Int?
    }

    fileprivate struct CellKey: LayoutValueKey {
        static let defaultValue = Cell()
    }
}

public extension View {
    /// The cell this view takes in an ``HADashboardGrid``.
    ///
    /// - Parameters:
    ///   - columns: How many columns wide. `nil` is the whole width of the grid.
    ///   - rows: How many rows tall. `nil` is as tall as the view's content.
    func haDashboardGridCell(columns: Int?, rows: Int?) -> some View {
        layoutValue(key: HADashboardGrid.CellKey.self, value: HADashboardGrid.Cell(columns: columns, rows: rows))
    }
}

#Preview {
    ScrollView {
        HADashboardGrid {
            Text("Full width, as tall as its content")
                .frame(maxWidth: .infinity, alignment: .leading)
                .haDashboardGridCell(columns: nil, rows: nil)
            ForEach(0 ..< 3) { index in
                Color.haPrimary.opacity(0.3)
                    .overlay(Text("6 × 1 (\(index))"))
                    .haDashboardGridCell(columns: 6, rows: 1)
            }
            ForEach(0 ..< 4) { index in
                Color.haWarningColor.opacity(0.3)
                    .overlay(Text("4 × 2 (\(index))"))
                    .haDashboardGridCell(columns: 4, rows: 2)
            }
        }
        .padding()
    }
}

extension HADashboardGrid: FrontendComponent {
    public static var frontendComponentName: String { "hui-grid-section" }
    public static var frontendComponentVersion: String { "2026-12-15" }
}
