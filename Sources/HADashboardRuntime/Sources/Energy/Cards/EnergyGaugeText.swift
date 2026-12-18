import Foundation

/// The words of the energy gauges, by their translation keys: the name under a gauge, its info
/// tooltip, and what a card says when there is no figure.
public enum EnergyGaugeText: String, CaseIterable, Sendable {
    /// "Net exported to the grid", "Net imported from the grid".
    case netReturnedGrid = "ui.panel.lovelace.cards.energy.grid_neutrality_gauge.net_returned_grid"
    case netConsumedGrid = "ui.panel.lovelace.cards.energy.grid_neutrality_gauge.net_consumed_grid"
    case gridNeutralityTooltip = "ui.panel.lovelace.cards.energy.grid_neutrality_gauge.energy_dependency"
    case gridNeutralityColors = "ui.panel.lovelace.cards.energy.grid_neutrality_gauge.color_explain"
    case gridNeutralityNotCalculated =
        "ui.panel.lovelace.cards.energy.grid_neutrality_gauge.grid_neutrality_not_calculated"
    /// "Self-consumed solar energy".
    case selfConsumedSolar = "ui.panel.lovelace.cards.energy.solar_consumed_gauge.self_consumed_solar_energy"
    case solarConsumedTooltip = "ui.panel.lovelace.cards.energy.solar_consumed_gauge.card_indicates_solar_energy_used"
    case solarConsumedBatteryTooltip =
        "ui.panel.lovelace.cards.energy.solar_consumed_gauge.card_indicates_solar_energy_used_charge_home_bat"
    /// "You have not produced any solar energy".
    case notProducedSolar = "ui.panel.lovelace.cards.energy.solar_consumed_gauge.not_produced_solar_energy"
    case solarConsumedNotCalculated =
        "ui.panel.lovelace.cards.energy.solar_consumed_gauge.self_consumed_solar_could_not_calc"
    /// "Self-sufficiency".
    case selfSufficiency = "ui.panel.lovelace.cards.energy.self_sufficiency_gauge.self_sufficiency_quota"
    case selfSufficiencyTooltip =
        "ui.panel.lovelace.cards.energy.self_sufficiency_gauge.card_indicates_self_sufficiency_quota"
    case selfSufficiencyNotCalculated =
        "ui.panel.lovelace.cards.energy.self_sufficiency_gauge.self_sufficiency_could_not_calc"
    /// "Low-carbon electricity consumed".
    case lowCarbonConsumed = "ui.panel.lovelace.cards.energy.carbon_consumed_gauge.low_carbon_energy_consumed"
    case lowCarbonTooltip = "ui.panel.lovelace.cards.energy.carbon_consumed_gauge.card_indicates_energy_used"
    case lowCarbonNotCalculated =
        "ui.panel.lovelace.cards.energy.carbon_consumed_gauge.low_carbon_energy_not_calculated"
    /// "Entity not found", for a carbon signal entity without a state.
    case entityNotFound = "ui.card.common.entity_not_found"
}
