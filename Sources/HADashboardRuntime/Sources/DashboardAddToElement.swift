import Foundation

/// What an entity can be added to on the server from its details: a new automation, as its
/// trigger, condition or action, or a new script, as its action. The frontend's
/// `getDefaultAddToActions`, which only an administrator is offered.
public enum DashboardAddToElement: String, CaseIterable, Sendable {
    case automationTrigger = "automation_trigger"
    case automationCondition = "automation_condition"
    case automationAction = "automation_action"
    case scriptAction = "script_action"

    /// Whether the element is one of a script, the others being an automation's.
    public var isScript: Bool {
        self == .scriptAction
    }

    /// The icon the frontend gives the element.
    public var icon: MaterialDesignIcons {
        switch self {
        case .automationTrigger: .robotOutlineIcon
        case .automationCondition: .playlistCheckIcon
        case .automationAction: .playCircleOutlineIcon
        case .scriptAction: .scriptTextOutlineIcon
        }
    }

    /// What the editor is told to add: `add_automation_element`.
    private var element: String {
        switch self {
        case .automationTrigger: "trigger"
        case .automationCondition: "condition"
        case .automationAction, .scriptAction: "action"
        }
    }

    /// The page that starts a new automation or script with the entity in it: the frontend's
    /// `addToActionHandler`.
    public func path(forEntityId entityId: String) -> String {
        var components = URLComponents()
        components.path = "/config/\(isScript ? "script" : "automation")/edit/new"
        components.queryItems = [
            URLQueryItem(name: "add_automation_element", value: element),
            URLQueryItem(name: "target_entity_id", value: entityId),
        ]
        return components.string ?? components.path
    }
}
