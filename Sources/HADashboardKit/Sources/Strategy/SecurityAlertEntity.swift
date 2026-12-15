import Foundation

/// An entity the user marked as a security alert: the frontend's `SecurityAlertEntityConfig`.
public struct SecurityAlertEntity: Equatable, Sendable {
    public let entity: String
    /// The severity the user picked. `nil` leaves it to the entity's kind.
    public let severity: SecurityAlertSeverity?

    public init(entity: String, severity: SecurityAlertSeverity? = nil) {
        self.entity = entity
        self.severity = severity
    }

    static func list(from value: LovelaceValue?) -> [SecurityAlertEntity] {
        (value?.arrayValue ?? []).compactMap { item in
            guard let entity = item["entity"]?.stringValue else {
                return nil
            }
            return SecurityAlertEntity(
                entity: entity,
                severity: item["severity"]?.stringValue.map { SecurityAlertSeverity(rawValue: $0) ?? .unknown }
            )
        }
    }

    var value: LovelaceValue {
        ["entity": .string(entity), "severity": LovelaceValue(severity?.rawValue)]
    }

    private static let dangerDeviceClasses: Set<String> = [
        "carbon_monoxide", "gas", "glass_break", "moisture", "safety", "smoke",
    ]

    /// The states in which an entity of this kind counts as alerting: the frontend's
    /// `computeAlertActiveStates`.
    public static func activeStates(for entityId: String) -> [String] {
        switch DashboardEntityState.domain(of: entityId) {
        case "alarm_control_panel": return ["triggered"]
        case "cover": return ["open"]
        case "lock": return ["jammed", "unlocked", "open"]
        default: return ["on"]
        }
    }

    /// Whether the alert is active for `state`, the entity's current state.
    public func isActive(state: String?) -> Bool {
        guard let state else {
            return false
        }
        return Self.activeStates(for: entity).contains(state)
    }

    /// The severity in effect: the user's choice, else `alert` for an alarm or a danger sensor and
    /// `warning` for everything else. The frontend's `resolveSecurityAlertSeverity`.
    public func resolvedSeverity(deviceClass: String?, entityExists: Bool) -> SecurityAlertSeverity {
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
