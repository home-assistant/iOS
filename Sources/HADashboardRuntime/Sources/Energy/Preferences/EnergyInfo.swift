import Foundation
import HADashboardKit

/// The reply to `energy/info`: the cost statistics the server keeps for priced meters, and the
/// integrations that can forecast solar production.
public struct EnergyInfo: Equatable, Sendable {
    /// The cost statistic of each priced meter, by the meter's statistic.
    public var costSensors: [String: String]
    public var solarForecastDomains: [String]

    public init(costSensors: [String: String] = [:], solarForecastDomains: [String] = []) {
        self.costSensors = costSensors
        self.solarForecastDomains = solarForecastDomains
    }

    public init(value: HADashboardValue) {
        self.init(
            costSensors: (value["cost_sensors"]?.objectValue ?? [:]).compactMapValues(\.stringValue),
            solarForecastDomains: (value["solar_forecast_domains"]?.arrayValue ?? []).compactMap(\.stringValue)
        )
    }
}
