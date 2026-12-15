import Foundation

/// What tapping something on a dashboard does: the frontend's `ActionConfig`.
public enum LovelaceAction: Equatable, Sendable {
    case none
    /// Opens the details of an entity: the one named, or the card's own.
    case moreInfo(entityId: String?)
    /// Toggles the card's entity.
    case toggle
    /// Opens another view of the dashboard (a relative path) or another page (one starting with `/`).
    case navigate(path: String, replace: Bool)
    case url(path: String)
    case performAction(LovelaceServiceCall)
    case assist(pipelineId: String?, startListening: Bool)
    /// An event for whatever hosts the dashboard. The home panel uses it for "add device" and
    /// "assign area", carried in the raw configuration.
    case fireDomEvent(LovelaceValue)
    case unknown(String)

    init?(value: LovelaceValue?) {
        guard let value, let action = value["action"]?.stringValue else {
            return nil
        }
        switch action {
        case "none":
            self = .none
        case "more-info":
            self = .moreInfo(entityId: value["entity"]?.stringValue)
        case "toggle":
            self = .toggle
        case "navigate":
            guard let path = value["navigation_path"]?.stringValue else {
                self = .none
                return
            }
            self = .navigate(path: path, replace: value["navigation_replace"]?.boolValue ?? false)
        case "url":
            guard let path = value["url_path"]?.stringValue else {
                self = .none
                return
            }
            self = .url(path: path)
        case "perform-action", "call-service":
            guard let call = LovelaceServiceCall(value: value) else {
                self = .none
                return
            }
            self = .performAction(call)
        case "assist":
            self = .assist(
                pipelineId: value["pipeline_id"]?.stringValue,
                startListening: value["start_listening"]?.boolValue ?? false
            )
        case "fire-dom-event":
            self = .fireDomEvent(value)
        default:
            self = .unknown(action)
        }
    }

    /// Whether a tap does anything: the frontend's `hasAction`.
    public var isActionable: Bool {
        self != .none
    }
}
