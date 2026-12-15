import Foundation

/// A button in a heading: the frontend's `ButtonHeadingBadgeConfig`.
public struct LovelaceHeadingButtonBadge: Equatable, Sendable {
    public let text: String?
    /// What the button says to assistive technology, when its text alone is not enough.
    public let label: String?
    public let icon: String?
    public let color: String?
    public let tapAction: LovelaceAction?

    public init(value: LovelaceValue) {
        self.text = value["text"]?.stringValue
        self.label = value["label"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.tapAction = LovelaceAction(value: value["tap_action"])
    }
}
