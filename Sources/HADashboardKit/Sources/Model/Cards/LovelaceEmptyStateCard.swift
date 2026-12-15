import Foundation

/// A message for a view with nothing in it: the frontend's `EmptyStateCardConfig`.
public struct LovelaceEmptyStateCard: Equatable, Sendable {
    public let icon: String?
    public let title: String?
    public let content: String?
    /// Draws the message alone, without a card around it.
    public let isContentOnly: Bool
    public let buttons: [LovelaceEmptyStateButton]

    public init(value: LovelaceValue) {
        self.icon = value["icon"]?.stringValue
        self.title = value["title"]?.stringValue
        self.content = value["content"]?.stringValue
        self.isContentOnly = value["content_only"]?.boolValue ?? false
        self.buttons = (value["buttons"]?.arrayValue ?? []).enumerated().map { index, button in
            LovelaceEmptyStateButton(value: button, index: index)
        }
    }
}
