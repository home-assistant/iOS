import Foundation

/// A badge in a view's header: the frontend's `LovelaceBadgeConfig`.
public struct LovelaceBadge: Equatable, Sendable, Identifiable {
    public let id: String
    public let type: String
    public let content: LovelaceBadgeContent
    public let visibility: [LovelaceCondition]
    /// The whole configuration, for what the typed model does not carry.
    public let raw: LovelaceValue

    init(value: LovelaceValue, index: Int) {
        // A bare entity id is the oldest way to write a badge.
        let value: LovelaceValue = value.stringValue.map { ["type": "entity", "entity": .string($0)] } ?? value
        self.raw = value
        self.type = value["type"]?.stringValue ?? "entity"
        self.visibility = LovelaceCondition.list(from: value["visibility"])
        switch type {
        case "entity":
            if let badge = LovelaceEntityBadge(value: value) {
                self.content = .entity(badge)
            } else {
                self.content = .unknown
            }
        case "shortcut":
            self.content = .shortcut(LovelaceShortcutBadge(value: value))
        case "alert":
            self.content = LovelaceAlertBadge(value: value).map(LovelaceBadgeContent.alert) ?? .unknown
        default:
            self.content = .unknown
        }
        self.id = "\(index):\(type):\(value["entity"]?.stringValue ?? "")"
    }
}
