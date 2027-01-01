@testable import HADashboardPanelsKit
import HADashboardUIKit

/// The energy dashboard's cards the snapshot tests draw, as the fixture preferences set them up:
/// every card the page draws of the period. Those of this moment are `DashboardEnergyNowSnapshotTests`'.
enum DashboardEnergySnapshotCard: String, CaseIterable {
    case distribution
    case gridBalance = "grid-balance"
    case gauges
    case sourcesTable = "sources-table"
    case usageGraph = "usage-graph"
    case solarGraph = "solar-graph"
    case gasGraph = "gas-graph"
    case waterGraph = "water-graph"
    case devicesGraph = "devices-graph"
    case devicesDetailGraph = "devices-detail-graph"
    case energySankey = "energy-sankey"
    case gasSankey = "gas-sankey"
    case waterSankey = "water-sankey"
    case compare

    var card: EnergyCard {
        switch self {
        case .distribution: .distribution
        case .gridBalance: .gridBalance
        case .gauges: .gaugeGrid(EnergyGaugeKind.allCases, columns: 2)
        case .sourcesTable: .sourcesTable(types: nil, onlyTotals: false, combine: nil)
        case .usageGraph: .usageGraph(combine: nil)
        case .solarGraph: .solarGraph(combine: nil)
        case .gasGraph: .gasGraph(combine: nil)
        case .waterGraph: .waterGraph(combine: nil)
        case .devicesGraph: .devicesGraph
        case .devicesDetailGraph: .devicesDetailGraph
        case .energySankey: .energySankey(groupByFloorAndArea: true)
        case .gasSankey: .gasSankey(groupByFloorAndArea: true)
        case .waterSankey: .waterSankey(groupByFloorAndArea: true)
        case .compare: .compare
        }
    }

    /// The compare banner is only there while a period is compared.
    var isComparing: Bool {
        self == .compare
    }
}
