import Foundation

/// A badge at the trailing edge of a heading card: the frontend's `LovelaceHeadingBadgeConfig`.
public struct LovelaceHeadingBadge: Equatable, Sendable, Identifiable {
    public let id: String
    public let content: LovelaceHeadingBadgeContent
    public let visibility: [LovelaceCondition]

    /// Reads one badge's configuration.
    public init(value: LovelaceValue) {
        self.init(value: value, index: 0)
    }

    init(value: LovelaceValue, index: Int) {
        // A bare entity id, from when a heading listed entities.
        let value: LovelaceValue = value.stringValue.map { ["type": "entity", "entity": .string($0)] } ?? value
        let type = value["type"]?.stringValue ?? "entity"
        self.visibility = LovelaceCondition.list(from: value["visibility"])
        switch type {
        case "button":
            self.content = .button(LovelaceHeadingButtonBadge(value: value))
        case "entity":
            if let badge = LovelaceHeadingEntityBadge(value: value) {
                self.content = .entity(badge)
            } else {
                self.content = .unsupported
            }
        default:
            self.content = .unsupported
        }
        self.id = "\(index):\(type):\(value["entity"]?.stringValue ?? value["text"]?.stringValue ?? "")"
    }
}
