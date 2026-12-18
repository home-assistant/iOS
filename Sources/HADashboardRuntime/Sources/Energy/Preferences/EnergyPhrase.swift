import Foundation

/// The frontend's energy phrases a label is built from, by their translation keys. Those with
/// `{name}` in English take the name they are given.
public enum EnergyPhrase: String, CaseIterable, Sendable {
    /// "Grid", "Solar", "Battery", "Gas", "Water".
    case grid = "ui.panel.lovelace.cards.energy.energy_distribution.grid"
    case solar = "ui.panel.lovelace.cards.energy.energy_distribution.solar"
    case battery = "ui.panel.lovelace.cards.energy.energy_distribution.battery"
    case gas = "ui.panel.lovelace.cards.energy.energy_distribution.gas"
    case water = "ui.panel.lovelace.cards.energy.energy_distribution.water"
    /// "{name} imported", "{name} exported", "{name} charged", "{name} discharged".
    case namedGridImported = "ui.panel.lovelace.cards.energy.energy_sources_table.named_grid_imported"
    case namedGridExported = "ui.panel.lovelace.cards.energy.energy_sources_table.named_grid_exported"
    case namedBatteryCharged = "ui.panel.lovelace.cards.energy.energy_sources_table.named_battery_charged"
    case namedBatteryDischarged = "ui.panel.lovelace.cards.energy.energy_sources_table.named_battery_discharged"
    /// "Solar total", "Battery total", "Grid total", "Gas total", "Water total", "Total costs".
    case solarTotal = "ui.panel.lovelace.cards.energy.energy_sources_table.solar_total"
    case batteryTotal = "ui.panel.lovelace.cards.energy.energy_sources_table.battery_total"
    case gridTotal = "ui.panel.lovelace.cards.energy.energy_sources_table.grid_total"
    case gasTotal = "ui.panel.lovelace.cards.energy.energy_sources_table.gas_total"
    case waterTotal = "ui.panel.lovelace.cards.energy.energy_sources_table.water_total"
    case totalCosts = "ui.panel.lovelace.cards.energy.energy_sources_table.total_costs"
    /// "{name} consumed", for the usage graph's grid import.
    case namedGridConsumed = "ui.panel.lovelace.cards.energy.energy_usage_graph.named_grid_consumed"
    /// The usage graph's combined "Grid", "Solar" and "Battery" bars.
    case combinedFromGrid = "ui.panel.lovelace.cards.energy.energy_usage_graph.combined_from_grid"
    case consumedSolar = "ui.panel.lovelace.cards.energy.energy_usage_graph.consumed_solar"
    case consumedBattery = "ui.panel.lovelace.cards.energy.energy_usage_graph.consumed_battery"
    /// "Untracked consumption" and "Over-reported consumption" of the devices detail graph.
    case untrackedConsumption = "ui.panel.lovelace.cards.energy.energy_devices_detail_graph.untracked_consumption"
    case overReportedConsumption =
        "ui.panel.lovelace.cards.energy.energy_devices_detail_graph.over_reported_consumption"
    /// "untracked", put in parentheses after a device that other devices are part of.
    case untracked = "ui.panel.lovelace.cards.energy.energy_devices_detail_graph.untracked"
}
