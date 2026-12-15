import Foundation

/// An entity's state in a heading: the frontend's `EntityHeadingBadgeConfig`.
public struct LovelaceHeadingEntityBadge: Equatable, Sendable {
    public let entity: String
    /// What the badge reads. `nil` is the entity's state.
    public let content: LovelaceEntityContent?
    public let icon: String?
    public let showsIcon: Bool
    public let color: String?
    public let tapAction: LovelaceAction?

    public init?(value: LovelaceValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        if let content = LovelaceEntityContent(value: value["content"]) {
            self.content = content
        } else if value["show_state"]?.boolValue == false {
            self.content = .hidden
        } else {
            self.content = LovelaceEntityContent(stateContent: value["state_content"])
        }
        self.icon = value["icon"]?.stringValue
        self.showsIcon = value["show_icon"]?.boolValue ?? true
        self.color = value["color"]?.stringValue
        self.tapAction = LovelaceAction(value: value["tap_action"])
    }
}
