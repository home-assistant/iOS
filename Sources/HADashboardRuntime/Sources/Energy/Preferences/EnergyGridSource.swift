import Foundation
import HADashboardKit

/// One grid connection of the energy dashboard: what it imported and exported, what that cost
/// and earned, and its live power. The frontend's `GridSourceTypeEnergyPreference`.
public struct EnergyGridSource: Equatable, Sendable {
    /// The meter of what was taken from the grid.
    public var importStatistic: String?
    /// The meter of what was sent back to it.
    public var exportStatistic: String?
    /// What the import cost, as a statistic of its own.
    public var costStatistic: String?
    /// What the export earned, as a statistic of its own.
    public var compensationStatistic: String?
    /// An entity, or a fixed number, that holds the price of one unit imported.
    public var priceEntity: String?
    public var priceNumber: Double?
    /// An entity, or a fixed number, that holds what one unit exported earns.
    public var exportPriceEntity: String?
    public var exportPriceNumber: Double?
    /// The live power through the connection.
    public var rateStatistic: String?
    /// Whether the power is set up from separate sensors (`power_config`), which counts as live
    /// power even before the server has made `stat_rate` from them.
    public var hasPowerConfig: Bool
    public var name: String?

    public init(
        importStatistic: String? = nil,
        exportStatistic: String? = nil,
        costStatistic: String? = nil,
        compensationStatistic: String? = nil,
        priceEntity: String? = nil,
        priceNumber: Double? = nil,
        exportPriceEntity: String? = nil,
        exportPriceNumber: Double? = nil,
        rateStatistic: String? = nil,
        hasPowerConfig: Bool = false,
        name: String? = nil
    ) {
        self.importStatistic = importStatistic
        self.exportStatistic = exportStatistic
        self.costStatistic = costStatistic
        self.compensationStatistic = compensationStatistic
        self.priceEntity = priceEntity
        self.priceNumber = priceNumber
        self.exportPriceEntity = exportPriceEntity
        self.exportPriceNumber = exportPriceNumber
        self.rateStatistic = rateStatistic
        self.hasPowerConfig = hasPowerConfig
        self.name = name
    }

    /// Reads one grid source of `energy/get_prefs`.
    public init(value: HADashboardValue) {
        self.init(
            importStatistic: EnergyDashboardPreferences.statistic(value["stat_energy_from"]),
            exportStatistic: EnergyDashboardPreferences.statistic(value["stat_energy_to"]),
            costStatistic: EnergyDashboardPreferences.statistic(value["stat_cost"]),
            compensationStatistic: EnergyDashboardPreferences.statistic(value["stat_compensation"]),
            priceEntity: EnergyDashboardPreferences.statistic(value["entity_energy_price"]),
            priceNumber: value["number_energy_price"]?.doubleValue,
            exportPriceEntity: EnergyDashboardPreferences.statistic(value["entity_energy_price_export"]),
            exportPriceNumber: value["number_energy_price_export"]?.doubleValue,
            rateStatistic: EnergyDashboardPreferences.statistic(value["stat_rate"]),
            hasPowerConfig: value["power_config"]?.objectValue != nil,
            name: EnergyDashboardPreferences.statistic(value["name"])
        )
    }

    /// Whether the import or the export is priced, so the sources table shows a cost column.
    public var hasCosts: Bool {
        costStatistic != nil || priceEntity != nil || priceNumber.map { $0 != 0 } == true
            || compensationStatistic != nil || exportPriceEntity != nil
            || exportPriceNumber.map { $0 != 0 } == true
    }
}
