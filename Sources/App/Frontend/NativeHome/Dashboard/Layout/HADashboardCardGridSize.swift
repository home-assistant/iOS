import Shared

/// The size a card takes in a section's grid once its options and its type's defaults are put
/// together: the frontend's `computeCardGridSize`. It is the renderer's: the parser reads what
/// the configuration asks for and leaves what a card type asks for to whoever lays cards out.
struct HADashboardCardGridSize: Equatable, Sendable {
    let columns: HADashboardGridColumns
    let rows: HADashboardGridRows

    init(columns: HADashboardGridColumns, rows: HADashboardGridRows) {
        self.columns = columns
        self.rows = rows
    }

    /// The number of columns of a section's grid: twelve for each column of the view it spans.
    static let columnsPerSectionColumn = 12

    init(options: HADashboardGridOptions) {
        switch options.columns ?? .count(Self.columnsPerSectionColumn) {
        case let .count(count):
            self.columns = .count(Self.clamp(count, min: options.minColumns, max: options.maxColumns))
        case .full:
            self.columns = .full
        }
        switch options.rows ?? .auto {
        case let .count(count):
            self.rows = .count(Self.clamp(count, min: options.minRows, max: options.maxRows))
        case .auto:
            self.rows = .auto
        }
    }

    private static func clamp(_ value: Int, min lower: Int?, max upper: Int?) -> Int {
        var value = value
        if let lower {
            value = max(value, lower)
        }
        if let upper {
            value = min(value, upper)
        }
        return value
    }
}
