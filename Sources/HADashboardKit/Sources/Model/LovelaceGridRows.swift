import Foundation

/// How tall a card is in a section's grid: `grid_options.rows`.
public enum LovelaceGridRows: Equatable, Sendable {
    /// A number of 56pt rows.
    case count(Int)
    /// As tall as the card's content.
    case auto

    init?(value: LovelaceValue?) {
        if let count = value?.intValue {
            self = .count(count)
        } else if value?.stringValue == "auto" {
            self = .auto
        } else {
            return nil
        }
    }
}
