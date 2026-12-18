import HADashboardUI

extension EnergyGaugeText {
    /// The frontend's words for a gauge's name, tooltip or fallback.
    func text(_ strings: DashboardPanelStrings) -> String {
        return switch self {
        case .netReturnedGrid: strings.energyGaugeNetReturnedGrid
        case .netConsumedGrid: strings.energyGaugeNetConsumedGrid
        case .gridNeutralityTooltip: strings.energyGaugeNeutralityTooltip
        case .gridNeutralityColors: strings.energyGaugeNeutralityColors
        case .gridNeutralityNotCalculated: strings.energyGaugeNeutralityNotCalculated
        case .selfConsumedSolar: strings.energyGaugeSelfConsumedSolar
        case .solarConsumedTooltip: strings.energyGaugeSolarConsumedTooltip
        case .solarConsumedBatteryTooltip: strings.energyGaugeSolarConsumedBatteryTooltip
        case .notProducedSolar: strings.energyGaugeNotProducedSolar
        case .solarConsumedNotCalculated: strings.energyGaugeSolarConsumedNotCalculated
        case .selfSufficiency: strings.energyGaugeSelfSufficiency
        case .selfSufficiencyTooltip: strings.energyGaugeSelfSufficiencyTooltip
        case .selfSufficiencyNotCalculated: strings.energyGaugeSelfSufficiencyNotCalculated
        case .lowCarbonConsumed: strings.energyGaugeLowCarbonConsumed
        case .lowCarbonTooltip: strings.energyGaugeLowCarbonTooltip
        case .lowCarbonNotCalculated: strings.energyGaugeLowCarbonNotCalculated
        case .entityNotFound: strings.energyGaugeEntityNotFound
        }
    }
}
