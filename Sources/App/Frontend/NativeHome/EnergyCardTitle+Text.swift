import HADashboardUI
import Shared

extension EnergyCardTitle {
    /// What the card is called on its header.
    var text: String {
        let card = L10n.NativeHome.Energy.Card.self
        let gauge = L10n.NativeHome.Energy.Gauge.self
        return switch self {
        case .distribution: L10n.NativeHome.Energy.distribution
        case .sourcesTable: L10n.NativeHome.Energy.totals
        case .powerSourcesGraph: card.powerProfile
        case .usageGraph: L10n.NativeHome.Energy.usage
        case .gasGraph: card.gasConsumption
        case .waterGraph: card.waterConsumption
        case .gridBalance: card.gridBalance
        case .gridNeutralityGauge: gauge.netConsumedGrid
        case .solarConsumedGauge: gauge.selfConsumedSolar
        case .selfSufficiencyGauge: gauge.selfSufficiency
        case .carbonConsumedGauge: gauge.lowCarbonConsumed
        case .solarGraph: card.solarProduction
        case .devicesDetailGraph: card.devicesDetail
        case .devicesGraph: L10n.NativeHome.Energy.devices
        case .sankey: card.energyFlow
        case .gasSankey: card.gasFlow
        case .waterSankey: card.waterFlow
        case .powerSankey: card.powerFlow
        case .waterFlowSankey: card.waterFlowNow
        case .gasFlowSankey: card.gasFlowNow
        }
    }
}
