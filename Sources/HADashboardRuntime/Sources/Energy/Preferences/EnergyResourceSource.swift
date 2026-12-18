import Foundation
import HADashboardKit

/// A gas or water meter: what was used, what it cost, and the live flow rate.
public struct EnergyResourceSource: Equatable, Sendable {
    public var statistic: String
    public var rateStatistic: String?
    public var costStatistic: String?
    /// An entity, or a fixed number, that holds the price of one unit.
    public var priceEntity: String?
    public var priceNumber: Double?
    public var unitOfMeasurement: String?
    public var name: String?

    public init(
        statistic: String,
        rateStatistic: String? = nil,
        costStatistic: String? = nil,
        priceEntity: String? = nil,
        priceNumber: Double? = nil,
        unitOfMeasurement: String? = nil,
        name: String? = nil
    ) {
        self.statistic = statistic
        self.rateStatistic = rateStatistic
        self.costStatistic = costStatistic
        self.priceEntity = priceEntity
        self.priceNumber = priceNumber
        self.unitOfMeasurement = unitOfMeasurement
        self.name = name
    }

    /// Reads one gas or water source of `energy/get_prefs`; `nil` without a statistic.
    public init?(value: HADashboardValue) {
        let statistic = { (key: String) in EnergyDashboardPreferences.statistic(value[key]) }
        guard let meter = statistic("stat_energy_from") else {
            return nil
        }
        self.init(
            statistic: meter,
            rateStatistic: statistic("stat_rate"),
            costStatistic: statistic("stat_cost"),
            priceEntity: statistic("entity_energy_price"),
            priceNumber: value["number_energy_price"]?.doubleValue,
            unitOfMeasurement: statistic("unit_of_measurement"),
            name: statistic("name")
        )
    }

    /// Whether it is priced, so the sources table shows a cost column.
    public var hasCosts: Bool {
        costStatistic != nil || priceEntity != nil || priceNumber.map { $0 != 0 } == true
    }
}
