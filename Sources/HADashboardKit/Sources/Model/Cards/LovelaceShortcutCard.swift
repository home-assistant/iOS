import Foundation

/// A shortcut to another page: the frontend's `ShortcutCardConfig`.
public struct LovelaceShortcutCard: Equatable, Sendable {
    public let label: String?
    public let description: String?
    public let icon: String?
    public let color: String?
    public let isVertical: Bool
    public let tapAction: LovelaceAction?

    public init(value: LovelaceValue) {
        self.label = value["label"]?.stringValue
        self.description = value["description"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.isVertical = value["vertical"]?.boolValue ?? false
        self.tapAction = LovelaceAction(value: value["tap_action"])
    }
}
