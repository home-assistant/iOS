import Foundation

/// A card's `grid_options`: the size it asks for in a section's grid.
///
/// A missing value is one the configuration leaves to the card's type, which is for whoever lays
/// the cards out to fill in: see ``merged(over:)``.
public struct LovelaceGridOptions: Equatable, Sendable {
    public var columns: LovelaceGridColumns?
    public var rows: LovelaceGridRows?
    public var minColumns: Int?
    public var maxColumns: Int?
    public var minRows: Int?
    public var maxRows: Int?

    public init(
        columns: LovelaceGridColumns? = nil,
        rows: LovelaceGridRows? = nil,
        minColumns: Int? = nil,
        maxColumns: Int? = nil,
        minRows: Int? = nil,
        maxRows: Int? = nil
    ) {
        self.columns = columns
        self.rows = rows
        self.minColumns = minColumns
        self.maxColumns = maxColumns
        self.minRows = minRows
        self.maxRows = maxRows
    }

    /// The frontend's grid has three times the columns `layout_options` was written for.
    private static let legacyColumnMultiplier = 3

    init(card: LovelaceValue) {
        if let options = card["grid_options"] {
            self.init(
                columns: LovelaceGridColumns(value: options["columns"]),
                rows: LovelaceGridRows(value: options["rows"]),
                minColumns: options["min_columns"]?.intValue,
                maxColumns: options["max_columns"]?.intValue,
                minRows: options["min_rows"]?.intValue,
                maxRows: options["max_rows"]?.intValue
            )
        } else if let options = card["layout_options"] {
            // The deprecated spelling, on a four-column grid.
            let multiplier = Self.legacyColumnMultiplier
            let columns: LovelaceGridColumns? = switch LovelaceGridColumns(value: options["grid_columns"]) {
            case let .count(count): .count(count * multiplier)
            case .full: .full
            case nil: nil
            }
            self.init(
                columns: columns,
                rows: LovelaceGridRows(value: options["grid_rows"]),
                minColumns: options["grid_min_columns"]?.intValue.map { $0 * multiplier },
                maxColumns: options["grid_max_columns"]?.intValue.map { $0 * multiplier },
                minRows: options["grid_min_rows"]?.intValue,
                maxRows: options["grid_max_rows"]?.intValue
            )
        } else {
            self.init()
        }
    }

    /// These options over `defaults`: what the configuration says wins, the card's type fills in
    /// the rest.
    public func merged(over defaults: LovelaceGridOptions) -> LovelaceGridOptions {
        LovelaceGridOptions(
            columns: columns ?? defaults.columns,
            rows: rows ?? defaults.rows,
            minColumns: minColumns ?? defaults.minColumns,
            maxColumns: maxColumns ?? defaults.maxColumns,
            minRows: minRows ?? defaults.minRows,
            maxRows: maxRows ?? defaults.maxRows
        )
    }
}
