import Foundation

/// An entity badge: the frontend's `EntityBadgeConfig`.
public struct LovelaceEntityBadge: Equatable, Sendable {
    public let entity: String
    public let name: LovelaceEntityContent?
    public let icon: String?
    public let color: String?
    public let showsName: Bool
    public let showsState: Bool
    public let showsIcon: Bool
    public let stateContent: LovelaceEntityContent?
    public let tapAction: LovelaceAction?

    public init?(value: LovelaceValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = LovelaceEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.showsName = value["show_name"]?.boolValue ?? false
        self.showsState = value["show_state"]?.boolValue ?? true
        self.showsIcon = value["show_icon"]?.boolValue ?? true
        self.stateContent = LovelaceEntityContent(stateContent: value["state_content"])
        self.tapAction = LovelaceAction(value: value["tap_action"])
    }
}
