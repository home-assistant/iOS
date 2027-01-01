import SwiftUI

public extension View {
    /// Gives the view the place a card takes on the grid of its section. It is to be the outermost
    /// thing done to the view, for the grid to see it.
    func dashboardGridCell(for card: HADashboardCard) -> some View {
        let size = card.gridSize
        let columns: Int? = if case let .count(count) = size.columns {
            count
        } else {
            nil
        }
        let rows: Int? = if case let .count(count) = size.rows {
            count
        } else {
            nil
        }
        return haDashboardGridCell(columns: columns, rows: rows)
    }
}
