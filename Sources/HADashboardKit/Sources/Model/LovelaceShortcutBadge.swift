import Foundation

/// The `shortcut` badge: an icon and a few words that act on a tap, with no entity behind them.
/// `ShortcutBadgeConfig` in the frontend.
public struct LovelaceShortcutBadge: Equatable, Sendable {
    public let text: String?
    public let icon: String?
    public let color: String?
    public let tapAction: LovelaceAction?

    public init(value: LovelaceValue) {
        self.text = value["text"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.tapAction = LovelaceAction(value: value["tap_action"])
    }
}
