import Foundation
import HADashboardKit

/// When an alert entity counts as alerting and how serious it is: what the frontend's security
/// strategies and cards work out from its state.
public extension SecurityAlertEntity {
    private static var dangerDeviceClasses: Set<String> {
        ["carbon_monoxide", "gas", "glass_break", "moisture", "safety", "smoke"]
    }

    /// The states in which an entity of this kind counts as alerting: the frontend's
    /// `computeAlertActiveStates`.
    static func activeStates(for entityId: String) -> [String] {
        switch DashboardEntityState.domain(of: entityId) {
        case "alarm_control_panel": return ["triggered"]
        case "cover": return ["open"]
        case "lock": return ["jammed", "unlocked", "open"]
        default: return ["on"]
        }
    }

    /// Whether the alert is active for `state`, the entity's current state.
    func isActive(state: String?) -> Bool {
        guard let state else {
            return false
        }
        return Self.activeStates(for: entity).contains(state)
    }

    /// The severity in effect: the user's choice, else `alert` for an alarm or a danger sensor and
    /// `warning` for everything else. The frontend's `resolveSecurityAlertSeverity`.
    func resolvedSeverity(deviceClass: String?, entityExists: Bool) -> SecurityAlertSeverity {
        if let severity {
            return severity
        }
        guard entityExists else {
            return .warning
        }
        switch DashboardEntityState.domain(of: entity) {
        case "alarm_control_panel":
            return .alert
        case "binary_sensor":
            return deviceClass.map(Self.dangerDeviceClasses.contains) == true ? .alert : .warning
        default:
            return .warning
        }
    }

    func resolvedSeverity(in hass: HomeAssistantSnapshot) -> SecurityAlertSeverity {
        let state = hass.states[entity]
        return resolvedSeverity(deviceClass: state?.deviceClass, entityExists: state != nil)
    }
}
