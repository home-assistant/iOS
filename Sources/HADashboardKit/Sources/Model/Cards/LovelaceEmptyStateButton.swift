import Foundation

/// A button under an empty state's message: the frontend's `EmptyStateButtonConfig`.
public struct LovelaceEmptyStateButton: Equatable, Sendable, Identifiable {
    public let id: String
    public let text: String
    public let icon: String?
    /// The frontend's button appearance: `filled`, `plain`, `outlined` or `accent`.
    public let appearance: String?
    public let tapAction: LovelaceAction?

    init(value: LovelaceValue, index: Int) {
        self.text = value["text"]?.stringValue ?? ""
        self.id = "\(index):\(text)"
        self.icon = value["icon"]?.stringValue
        self.appearance = value["appearance"]?.stringValue
        self.tapAction = LovelaceAction(value: value["tap_action"])
    }
}
