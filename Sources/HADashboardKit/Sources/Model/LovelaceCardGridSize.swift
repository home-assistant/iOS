import Foundation

/// The size a card takes in a section's grid once its options and its type's defaults are put
/// together: the frontend's `computeCardGridSize`.
public struct LovelaceCardGridSize: Equatable, Sendable {
    public let columns: LovelaceGridColumns
    public let rows: LovelaceGridRows

    public init(columns: LovelaceGridColumns, rows: LovelaceGridRows) {
        self.columns = columns
        self.rows = rows
    }

    /// The number of columns of a section's grid: twelve for each column of the view it spans.
    public static let columnsPerSectionColumn = 12

    init(options: LovelaceGridOptions) {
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
