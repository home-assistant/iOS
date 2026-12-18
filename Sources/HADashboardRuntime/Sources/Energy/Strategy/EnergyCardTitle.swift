import Foundation

/// The title of an energy card, by its translation key, which the app localizes.
public enum EnergyCardTitle: String, CaseIterable, Sendable {
    /// "Energy distribution".
    case distribution = "ui.panel.energy.cards.energy_distribution_title"
    /// "Totals".
    case sourcesTable = "ui.panel.energy.cards.energy_sources_table_title"
    /// "Power profile".
    case powerSourcesGraph = "ui.panel.energy.cards.power_sources_graph_title"
    /// "Electricity".
    case usageGraph = "ui.panel.energy.cards.energy_usage_graph_title"
    /// "Gas consumption".
    case gasGraph = "ui.panel.energy.cards.energy_gas_graph_title"
    /// "Water consumption".
    case waterGraph = "ui.panel.energy.cards.energy_water_graph_title"
    /// "Grid energy balance".
    case gridBalance = "ui.panel.energy.cards.energy_grid_balance_title"
    case gridNeutralityGauge = "ui.panel.energy.cards.energy_grid_neutrality_gauge_title"
    case solarConsumedGauge = "ui.panel.energy.cards.energy_solar_consumed_gauge_title"
    case selfSufficiencyGauge = "ui.panel.energy.cards.energy_self_sufficiency_gauge_title"
    case carbonConsumedGauge = "ui.panel.energy.cards.energy_carbon_consumed_gauge_title"
    /// "Solar production".
    case solarGraph = "ui.panel.energy.cards.energy_solar_graph_title"
    /// "Individual devices detail".
    case devicesDetailGraph = "ui.panel.energy.cards.energy_devices_detail_graph_title"
    /// "Individual devices".
    case devicesGraph = "ui.panel.energy.cards.energy_devices_graph_title"
    /// "Energy flow".
    case sankey = "ui.panel.energy.cards.energy_sankey_title"
    /// "Gas flow", "Water flow".
    case gasSankey = "ui.panel.energy.cards.gas_sankey_title"
    case waterSankey = "ui.panel.energy.cards.water_sankey_title"
    /// "Current power flow", "Current water flow", "Current gas flow".
    case powerSankey = "ui.panel.energy.cards.power_sankey_title"
    case waterFlowSankey = "ui.panel.energy.cards.water_flow_sankey_title"
    case gasFlowSankey = "ui.panel.energy.cards.gas_flow_sankey_title"
}
