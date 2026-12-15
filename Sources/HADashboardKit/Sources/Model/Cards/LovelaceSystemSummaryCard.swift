import Foundation

/// The configuration the `repairs`, `updates` and `discovered-devices` cards share: a tile that
/// counts something only an administrator acts on.
public struct LovelaceSystemSummaryCard: Equatable, Sendable {
    /// Leaves the card out while there is nothing to count.
    public let hidesWhenEmpty: Bool
    public let isVertical: Bool
    public let tapAction: LovelaceAction?

    public init(value: LovelaceValue) {
        self.hidesWhenEmpty = value["hide_empty"]?.boolValue ?? false
        self.isVertical = value["vertical"]?.boolValue ?? false
        self.tapAction = LovelaceAction(value: value["tap_action"])
    }
}
