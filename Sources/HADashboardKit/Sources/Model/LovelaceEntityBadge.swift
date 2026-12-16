import Foundation

/// The `entity` badge: an entity's icon beside a line about it, under an optional small label.
/// `EntityBadgeConfig` in the frontend.
///
/// The options from before `label` and `content` (`name`, `show_name`, `show_state`,
/// `state_content`, `display_type`) are read into those two, the way the frontend's
/// `migrateEntityBadgeConfig` does, so a renderer only looks at the current ones.
public struct LovelaceEntityBadge: Equatable, Sendable {
    public let entity: String
    /// The small line over the content. `nil` for none.
    public let label: LovelaceEntityContent?
    /// What the badge says. `nil` is the entity's state; `.hidden` leaves the icon alone.
    public let content: LovelaceEntityContent?
    public let icon: String?
    public let color: String?
    public let showsIcon: Bool
    /// Whether the entity's picture (a person's photo) stands in for its icon.
    public let showsEntityPicture: Bool
    public let tapAction: LovelaceAction?

    /// The frontend's `DEFAULT_NAME_PARTS`: what a name is when the badge asks for one and gives none.
    private static let defaultName = LovelaceEntityContent.parts([.name(.device), .name(.entity)])

    public init?(value: LovelaceValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.showsIcon = value["show_icon"]?.boolValue ?? true
        self.showsEntityPicture = value["show_entity_picture"]?.boolValue ?? false
        self.tapAction = LovelaceAction(value: value["tap_action"])

        let label = LovelaceEntityContent(value: value["label"])
        let content = LovelaceEntityContent(value: value["content"])
        let legacyKeys = ["name", "show_name", "show_state", "state_content", "display_type"]
        guard legacyKeys.contains(where: { value[$0] != nil }) else {
            self.label = label
            self.content = content
            return
        }
        let displayType = value["display_type"]?.stringValue
        let showsName = value["show_name"]?.boolValue ?? (displayType == "complete")
        let showsState = value["show_state"]?.boolValue ?? (displayType != "minimal")
        let name = LovelaceEntityContent(name: value["name"]) ?? Self.defaultName
        self.label = value["label"] != nil ? label : (showsName && showsState ? name : nil)
        if value["content"] != nil {
            self.content = content
        } else if showsState {
            self.content = LovelaceEntityContent(stateContent: value["state_content"])
        } else if showsName {
            self.content = name
        } else {
            self.content = .hidden
        }
    }
}
