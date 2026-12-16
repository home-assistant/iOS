import Foundation

/// A badge at the trailing edge of a heading card: the frontend's `LovelaceHeadingBadgeConfig`.
public struct LovelaceHeadingBadge: Equatable, Sendable, Identifiable {
    public let id: String
    /// The badge's `type`, as written. A badge with none is an `entity` one.
    public let type: String
    public let content: LovelaceHeadingBadgeContent
    public let visibility: [LovelaceCondition]
    /// The whole configuration, for what the typed model does not carry.
    public let raw: LovelaceValue

    /// Reads one badge's configuration.
    public init(value: LovelaceValue) {
        self.init(value: value, index: 0)
    }

    init(value: LovelaceValue, index: Int) {
        // A bare entity id, from when a heading listed entities.
        let value: LovelaceValue = value.stringValue.map { ["type": "entity", "entity": .string($0)] } ?? value
        self.raw = value
        self.type = value["type"]?.stringValue ?? "entity"
        self.visibility = LovelaceCondition.list(from: value["visibility"])
        switch type {
        case "button":
            self.content = .button(LovelaceHeadingButtonBadge(value: value))
        case "entity":
            if let badge = LovelaceHeadingEntityBadge(value: value) {
                self.content = .entity(badge)
            } else {
                self.content = .unknown
            }
        default:
            self.content = .unknown
        }
        self.id = "\(index):\(type):\(value["entity"]?.stringValue ?? value["text"]?.stringValue ?? "")"
    }
}
