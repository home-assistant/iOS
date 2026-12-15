import Foundation

/// The groups the home dashboard sorts a home into: the frontend's `HomeSummary`.
public enum HomeSummary: String, Equatable, Sendable {
    case alerts
    case light
    case climate
    case security
    case mediaPlayers = "media_players"
    case maintenance
    case energy
    case persons
    case unknown

    /// In the frontend's order, which is the order an area view lists its groups in.
    public static let all: [HomeSummary] = [
        .alerts, .light, .climate, .security, .mediaPlayers, .maintenance, .energy, .persons,
    ]

    /// `HOME_SUMMARIES_ICONS`.
    public var icon: String {
        switch self {
        case .alerts: return "mdi:alarm-plus"
        case .light: return "mdi:lamps"
        case .climate: return "mdi:home-thermometer"
        case .security: return "mdi:security"
        case .mediaPlayers: return "mdi:multimedia"
        case .maintenance: return "mdi:wrench"
        case .energy: return "mdi:lightning-bolt"
        case .persons: return "mdi:account-multiple"
        case .unknown: return "mdi:help-circle-outline"
        }
    }

    /// `HOME_SUMMARIES_COLORS`: the name of one of the frontend's theme colors.
    public var color: String {
        switch self {
        case .alerts: return "red"
        case .light: return "amber"
        case .climate: return "deep-orange"
        case .security: return "blue-grey"
        case .mediaPlayers: return "blue"
        case .maintenance: return "grey"
        case .energy: return "amber"
        case .persons: return "green"
        case .unknown: return "grey"
        }
    }

    /// `HOME_SUMMARIES_FILTERS`: which entities belong to the group.
    public var filters: [EntityFilter] {
        switch self {
        case .light:
            return [EntityFilter(domain: ["light"], entityCategory: ["none"])]
        case .climate:
            return [
                EntityFilter(domain: ["climate"], entityCategory: ["none"]),
                EntityFilter(domain: ["humidifier"], entityCategory: ["none"]),
                EntityFilter(domain: ["fan"], entityCategory: ["none"]),
                EntityFilter(domain: ["water_heater"], entityCategory: ["none"]),
                EntityFilter(
                    domain: ["cover"],
                    deviceClass: ["awning", "blind", "curtain", "shade", "shutter", "window", "none"],
                    entityCategory: ["none"]
                ),
                EntityFilter(domain: ["binary_sensor"], deviceClass: ["window"], entityCategory: ["none"]),
            ]
        case .security:
            return [
                EntityFilter(domain: ["camera"], entityCategory: ["none"]),
                EntityFilter(domain: ["alarm_control_panel"], entityCategory: ["none"]),
                EntityFilter(domain: ["lock"], entityCategory: ["none"]),
                EntityFilter(
                    domain: ["cover"],
                    deviceClass: ["door", "garage", "gate", "window"],
                    entityCategory: ["none"]
                ),
                EntityFilter(
                    domain: ["binary_sensor"],
                    deviceClass: [
                        "lock", "door", "window", "garage_door", "opening", "carbon_monoxide", "gas",
                        "glass_break", "moisture", "safety", "smoke", "tamper",
                    ],
                    entityCategory: ["none"]
                ),
                // Tamper sensors count even when the integration files them under diagnostics.
                EntityFilter(domain: ["binary_sensor"], deviceClass: ["tamper"], entityCategory: ["diagnostic"]),
            ]
        case .mediaPlayers:
            return [EntityFilter(domain: ["media_player"], entityCategory: ["none"])]
        case .maintenance:
            return [
                EntityFilter(domain: ["sensor"], deviceClass: ["battery"]),
                EntityFilter(domain: ["binary_sensor"], deviceClass: ["battery", "problem"]),
            ]
        case .persons:
            return [EntityFilter(domain: ["person"])]
        case .alerts, .energy, .unknown:
            return []
        }
    }
}
