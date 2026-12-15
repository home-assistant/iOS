import Foundation

/// How wide a card is in a section's twelve-column grid: `grid_options.columns`.
public enum LovelaceGridColumns: Equatable, Sendable {
    case count(Int)
    /// The whole width of the section, however many columns it spans.
    case full

    init?(value: LovelaceValue?) {
        if let count = value?.intValue {
            self = .count(count)
        } else if value?.stringValue == "full" {
            self = .full
        } else {
            return nil
        }
    }
}
