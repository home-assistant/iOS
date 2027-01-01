import HADashboardRuntimeKit
import HADashboardUIKit

/// An action a dashboard performs, as an automation writes it and back.
enum DashboardConfigPerformAction {
    private static let shared = ["target", "data"]

    /// What the form of an automation's action reads.
    static func service(of action: HADashboardValue?) -> HADashboardValue {
        var service: [String: HADashboardValue] = [:]
        service["action"] = [action?["perform_action"], action?["service"]].compactMap(\.self)
            .first { $0.stringValue?.isEmpty == false }
        for key in shared {
            service[key] = action?[key]
        }
        // The older name of the data.
        service["data"] = service["data"] ?? action?["service_data"]
        return .object(service)
    }

    /// The dashboard's action with what the form changed, and everything the form does not show.
    static func applying(_ service: HADashboardValue, to action: HADashboardValue?) -> HADashboardValue {
        var written = action?.objectValue ?? [:]
        written["perform_action"] = service["action"]
        written["service"] = nil
        written["service_data"] = nil
        for key in shared {
            written[key] = service[key]
        }
        // Empty data stays, so that the fields that were cleared do not get their defaults back.
        if service["target"]?.objectValue?.isEmpty == true {
            written["target"] = nil
        }
        if let name = written["action"]?.stringValue, name == "call-service" {
            written["action"] = "perform-action"
        }
        return .object(written)
    }
}
