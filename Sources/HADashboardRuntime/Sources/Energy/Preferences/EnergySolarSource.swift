import Foundation
import HADashboardKit

/// Solar panels: what they produced, their live power and the forecasts made for them.
public struct EnergySolarSource: Equatable, Sendable {
    public var statistic: String
    public var rateStatistic: String?
    /// The config entries of the integrations that forecast their production, for
    /// `energy/solar_forecast`.
    public var forecastConfigEntries: [String]
    public var name: String?

    public init(
        statistic: String,
        rateStatistic: String? = nil,
        forecastConfigEntries: [String] = [],
        name: String? = nil
    ) {
        self.statistic = statistic
        self.rateStatistic = rateStatistic
        self.forecastConfigEntries = forecastConfigEntries
        self.name = name
    }

    /// Reads one solar source of `energy/get_prefs`; `nil` without a statistic.
    public init?(value: HADashboardValue) {
        guard let statistic = EnergyDashboardPreferences.statistic(value["stat_energy_from"]) else {
            return nil
        }
        self.init(
            statistic: statistic,
            rateStatistic: EnergyDashboardPreferences.statistic(value["stat_rate"]),
            forecastConfigEntries: (value["config_entry_solar_forecast"]?.arrayValue ?? [])
                .compactMap(EnergyDashboardPreferences.statistic),
            name: EnergyDashboardPreferences.statistic(value["name"])
        )
    }
}
