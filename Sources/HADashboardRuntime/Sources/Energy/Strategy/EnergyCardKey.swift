import Foundation

/// A card the user can hide from the energy dashboard, by the key `hidden_cards` stores it under
/// (`<view>.<card type>`): the frontend's `ENERGY_CARD_CATALOG`, in its order. The compare banner,
/// the date selection and the badges are not in it and cannot be hidden.
public enum EnergyCardKey: String, CaseIterable, Sendable {
    case overviewDistribution = "overview.energy-distribution"
    case overviewSourcesTable = "overview.energy-sources-table"
    case overviewPowerSourcesGraph = "overview.power-sources-graph"
    case overviewUsageGraph = "overview.energy-usage-graph"
    /// The Summary's gas row: the gas graph, or the gas sankey when only gas devices are set up.
    case overviewGasGraph = "overview.energy-gas-graph"
    /// The Summary's water row: the water graph, or the water sankey when only water devices are.
    case overviewWaterGraph = "overview.energy-water-graph"
    case electricityDistribution = "electricity.energy-distribution"
    case electricityGridBalance = "electricity.energy-grid-balance"
    case electricityGridNeutralityGauge = "electricity.energy-grid-neutrality-gauge"
    case electricitySolarConsumedGauge = "electricity.energy-solar-consumed-gauge"
    case electricitySelfSufficiencyGauge = "electricity.energy-self-sufficiency-gauge"
    case electricityCarbonConsumedGauge = "electricity.energy-carbon-consumed-gauge"
    case electricityUsageGraph = "electricity.energy-usage-graph"
    case electricitySolarGraph = "electricity.energy-solar-graph"
    case electricitySourcesTable = "electricity.energy-sources-table"
    case electricityDevicesDetailGraph = "electricity.energy-devices-detail-graph"
    case electricityDevicesGraph = "electricity.energy-devices-graph"
    case electricitySankey = "electricity.energy-sankey"
    case gasGraph = "gas.energy-gas-graph"
    case gasSourcesTable = "gas.energy-sources-table"
    case gasSankey = "gas.gas-sankey"
    case waterGraph = "water.energy-water-graph"
    case waterSourcesTable = "water.energy-sources-table"
    case waterSankey = "water.water-sankey"
    case nowPowerSourcesGraph = "now.power-sources-graph"
    case nowPowerSankey = "now.power-sankey"
    case nowWaterFlowSankey = "now.water-flow-sankey"
    case nowGasFlowSankey = "now.gas-flow-sankey"

    /// The view the card is on.
    public var view: EnergyViewPath {
        let path = rawValue.split(separator: ".").first.map(String.init) ?? ""
        return EnergyViewPath(rawValue: path) ?? .setup
    }

    /// What the customise dialog calls it, and the title it is drawn with.
    public var title: EnergyCardTitle {
        switch self {
        case .overviewDistribution, .electricityDistribution: .distribution
        case .overviewSourcesTable, .electricitySourcesTable, .gasSourcesTable, .waterSourcesTable: .sourcesTable
        case .overviewPowerSourcesGraph, .nowPowerSourcesGraph: .powerSourcesGraph
        case .overviewUsageGraph, .electricityUsageGraph: .usageGraph
        case .overviewGasGraph, .gasGraph: .gasGraph
        case .overviewWaterGraph, .waterGraph: .waterGraph
        case .electricityGridBalance: .gridBalance
        case .electricityGridNeutralityGauge: .gridNeutralityGauge
        case .electricitySolarConsumedGauge: .solarConsumedGauge
        case .electricitySelfSufficiencyGauge: .selfSufficiencyGauge
        case .electricityCarbonConsumedGauge: .carbonConsumedGauge
        case .electricitySolarGraph: .solarGraph
        case .electricityDevicesDetailGraph: .devicesDetailGraph
        case .electricityDevicesGraph: .devicesGraph
        case .electricitySankey: .sankey
        case .gasSankey: .gasSankey
        case .waterSankey: .waterSankey
        case .nowPowerSankey: .powerSankey
        case .nowWaterFlowSankey: .waterFlowSankey
        case .nowGasFlowSankey: .gasFlowSankey
        }
    }

    /// Whether the preferences give the card anything to show.
    public func isApplicable(to preferences: EnergyDashboardPreferences) -> Bool {
        let prefs = preferences
        switch self {
        case .overviewDistribution, .electricityDistribution:
            return prefs.hasGridSource || prefs.hasBattery || prefs.hasSolar
        case .overviewSourcesTable:
            return !prefs.sources.isEmpty
        case .overviewPowerSourcesGraph, .nowPowerSourcesGraph:
            return prefs.hasPowerSources
        case .overviewUsageGraph, .electricityUsageGraph:
            return prefs.hasGridSource || prefs.hasBattery || prefs.hasHomeSource
        case .overviewGasGraph:
            return prefs.hasGasSource || prefs.hasGasDevices
        case .overviewWaterGraph:
            return prefs.hasWaterSource || prefs.hasWaterDevices
        case .electricityGridBalance:
            return prefs.hasGridSource && prefs.hasReturn
        case .electricityGridNeutralityGauge:
            return prefs.hasReturn
        case .electricitySolarConsumedGauge:
            return prefs.hasSolar && prefs.hasReturn
        case .electricitySelfSufficiencyGauge:
            return prefs.hasSolar && prefs.hasGridSource
        case .electricityCarbonConsumedGauge:
            return prefs.hasGridSource
        case .electricitySolarGraph:
            return prefs.hasSolar
        case .electricitySourcesTable:
            return prefs.hasEnergySource
        case .electricityDevicesDetailGraph, .electricityDevicesGraph, .electricitySankey:
            return prefs.hasDeviceConsumption
        case .gasGraph, .gasSourcesTable:
            return prefs.hasGasSource
        case .gasSankey:
            return prefs.hasGasDevices
        case .waterGraph, .waterSourcesTable:
            return prefs.hasWaterSource
        case .waterSankey:
            return prefs.hasWaterDevices
        case .nowPowerSankey:
            return prefs.hasPowerDevices
        case .nowWaterFlowSankey:
            return prefs.hasWaterRateDevices
        case .nowGasFlowSankey:
            return prefs.hasGasRateDevices
        }
    }

    /// Whether the card is drawn: it applies and is not hidden (the frontend's
    /// `isEnergyCardVisible`).
    public func isVisible(for preferences: EnergyDashboardPreferences, hidden: Set<String>) -> Bool {
        isApplicable(to: preferences) && !hidden.contains(rawValue)
    }

    /// Whether every card a view would draw is hidden; a view with nothing applicable is not.
    public static func isViewEmpty(
        _ view: EnergyViewPath,
        preferences: EnergyDashboardPreferences,
        hidden: Set<String>
    ) -> Bool {
        let applicable = allCases.filter { $0.view == view && $0.isApplicable(to: preferences) }
        return !applicable.isEmpty && applicable.allSatisfy { hidden.contains($0.rawValue) }
    }
}
