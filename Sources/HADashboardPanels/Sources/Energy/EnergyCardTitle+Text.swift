import HADashboardUI

extension EnergyCardTitle {
    /// What the card is called on its header.
    func text(_ strings: DashboardPanelStrings) -> String {
        return switch self {
        case .distribution: strings.energyDistribution
        case .sourcesTable: strings.energyTotals
        case .powerSourcesGraph: strings.energyCardPowerProfile
        case .usageGraph: strings.energyUsage
        case .gasGraph: strings.energyCardGasConsumption
        case .waterGraph: strings.energyCardWaterConsumption
        case .gridBalance: strings.energyCardGridBalance
        case .gridNeutralityGauge: strings.energyGaugeNetConsumedGrid
        case .solarConsumedGauge: strings.energyGaugeSelfConsumedSolar
        case .selfSufficiencyGauge: strings.energyGaugeSelfSufficiency
        case .carbonConsumedGauge: strings.energyGaugeLowCarbonConsumed
        case .solarGraph: strings.energyCardSolarProduction
        case .devicesDetailGraph: strings.energyCardDevicesDetail
        case .devicesGraph: strings.energyDevices
        case .sankey: strings.energyCardEnergyFlow
        case .gasSankey: strings.energyCardGasFlow
        case .waterSankey: strings.energyCardWaterFlow
        case .powerSankey: strings.energyCardPowerFlow
        case .waterFlowSankey: strings.energyCardWaterFlowNow
        case .gasFlowSankey: strings.energyCardGasFlowNow
        }
    }
}
