import Foundation
import HADashboardKit

/// A meter of everything the home used, which then stands for the home's consumption instead of
/// working it out from the other meters.
public struct EnergyHomeSource: Equatable, Sendable {
    public var statistic: String
    public var rateStatistic: String?
    public var name: String?

    public init(statistic: String, rateStatistic: String? = nil, name: String? = nil) {
        self.statistic = statistic
        self.rateStatistic = rateStatistic
        self.name = name
    }

    /// Reads one home source of `energy/get_prefs`; `nil` without a statistic.
    public init?(value: HADashboardValue) {
        guard let statistic = EnergyDashboardPreferences.statistic(value["stat_energy_to"]) else {
            return nil
        }
        self.init(
            statistic: statistic,
            rateStatistic: EnergyDashboardPreferences.statistic(value["stat_rate"]),
            name: EnergyDashboardPreferences.statistic(value["name"])
        )
    }
}
