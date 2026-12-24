import Foundation

/// The actions the system's pages perform (`call_service`), each as `<domain>.<service>`: the
/// system log emptied, the YAML configuration reloaded, Home Assistant restarted.
///
/// These are the only actions ``SystemPagesAppIntent`` performs.
public enum SystemPagesAction: String, CaseIterable, Sendable {
    case clearSystemLog = "system_log.clear"
    case reloadAll = "homeassistant.reload_all"
    case restart = "homeassistant.restart"

    /// What a `call_service` message may hold.
    static let messageFields: Set<String> = ["domain", "service", "service_data"]
    /// The one thing a restart is told: to start without custom integrations.
    static let safeModeField = "safe_mode"

    /// The action a message performs, or `nil` when it is none of these.
    public init?(fields: [String: Any]) {
        guard let domain = fields["domain"] as? String, let service = fields["service"] as? String else {
            return nil
        }
        self.init(rawValue: "\(domain).\(service)")
    }

    /// Whether a `call_service` message is one the pages send: an action of these, with nothing
    /// beside it but, for a restart, whether it is into safe mode.
    public static func allows(fields: [String: Any]) -> Bool {
        guard Set(fields.keys).isSubset(of: messageFields), let action = SystemPagesAction(fields: fields) else {
            return false
        }
        guard let data = fields["service_data"] else {
            return true
        }
        return action == .restart && (data as? [String: Any]).map { Set($0.keys) == [safeModeField] } == true
    }
}
