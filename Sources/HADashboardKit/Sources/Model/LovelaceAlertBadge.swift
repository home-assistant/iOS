import Foundation

/// The `alert` badge: an entity in one colour while it needs attention and another while it does
/// not. `AlertBadgeConfig` in the frontend.
public struct LovelaceAlertBadge: Equatable, Sendable {
    public let entity: String
    public let name: LovelaceEntityContent?
    public let icon: String?
    /// A colour name of the frontend's for the entity while it is in one of its alert states.
    public let alertColor: String?
    /// The colour for the rest of the time.
    public let clearColor: String?
    public let showsName: Bool
    public let showsState: Bool
    public let showsIcon: Bool
    public let tapAction: LovelaceAction?

    public init?(value: LovelaceValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = LovelaceEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.alertColor = value["alert_color"]?.stringValue
        self.clearColor = value["clear_color"]?.stringValue
        self.showsName = value["show_name"]?.boolValue ?? true
        self.showsState = value["show_state"]?.boolValue ?? false
        self.showsIcon = value["show_icon"]?.boolValue ?? true
        self.tapAction = LovelaceAction(value: value["tap_action"])
    }
}
