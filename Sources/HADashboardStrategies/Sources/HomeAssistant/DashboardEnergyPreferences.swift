import Foundation
import HADashboardKit

/// What the home dashboard needs from the energy settings: the frontend's `EnergyPreferences`,
/// reduced to the two questions the strategy asks of it.
public struct DashboardEnergyPreferences: Equatable, Sendable {
    /// Whether a grid source with a consumption statistic is configured, which is what gives the
    /// "Today's energy" summary something to show.
    public let hasGridConsumption: Bool
    /// The state-of-charge sensors of the home batteries. They run low in normal use, so the
    /// maintenance summary does not count them as low batteries.
    public let homeBatteryStateOfChargeEntities: Set<String>

    public init(hasGridConsumption: Bool = false, homeBatteryStateOfChargeEntities: Set<String> = []) {
        self.hasGridConsumption = hasGridConsumption
        self.homeBatteryStateOfChargeEntities = homeBatteryStateOfChargeEntities
    }

    /// Reads the reply to `energy/get_prefs`.
    public init(value: HADashboardValue) {
        var hasGridConsumption = false
        var batteries: Set<String> = []
        for source in value["energy_sources"]?.arrayValue ?? [] {
            switch source["type"]?.stringValue {
            case "grid":
                if let statistic = source["stat_energy_from"]?.stringValue, !statistic.isEmpty {
                    hasGridConsumption = true
                }
            case "battery":
                if let entity = source["stat_soc"]?.stringValue, !entity.isEmpty {
                    batteries.insert(entity)
                }
            default:
                break
            }
        }
        self.init(hasGridConsumption: hasGridConsumption, homeBatteryStateOfChargeEntities: batteries)
    }
}
