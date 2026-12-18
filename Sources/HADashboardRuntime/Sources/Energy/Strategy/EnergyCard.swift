import Foundation

/// A card of the energy dashboard with the configuration the strategy gives it.
///
/// `combine` is the card's own `combine_sources`: `nil` follows the collection's flag (and, when
/// that is unset, the card's default). The sankeys' `groupByFloorAndArea` is both
/// `group_by_floor` and `group_by_area`.
public enum EnergyCard: Equatable, Sendable {
    /// The banner of what is being compared; hidden until compare is on.
    case compare
    case distribution
    case gridBalance
    case gauge(EnergyGaugeKind)
    /// Several gauges in a nested grid of `columns` columns, as the Electricity sidebar draws them.
    case gaugeGrid([EnergyGaugeKind], columns: Int)
    /// The totals table, of the given kinds of source (all when `nil`).
    case sourcesTable(types: [EnergySourceKind]?, onlyTotals: Bool, combine: Bool?)
    case usageGraph(combine: Bool?)
    case solarGraph(combine: Bool?)
    case gasGraph(combine: Bool?)
    case waterGraph(combine: Bool?)
    case devicesDetailGraph
    case devicesGraph
    case energySankey(groupByFloorAndArea: Bool)
    case gasSankey(groupByFloorAndArea: Bool)
    case waterSankey(groupByFloorAndArea: Bool)
    case powerSourcesGraph(combine: Bool?, showsLegend: Bool)
    case powerSankey(groupByFloorAndArea: Bool)
    case waterFlowSankey(groupByFloorAndArea: Bool)
    case gasFlowSankey(groupByFloorAndArea: Bool)
    /// Nothing is set up yet.
    case setupWizard

    /// The title it is drawn with, `nil` for the cards the strategy gives none (the compare
    /// banner, the gauges, the grid balance, which titles itself "Grid energy balance", and the
    /// wizard).
    public var title: EnergyCardTitle? {
        switch self {
        case .distribution: .distribution
        case .sourcesTable: .sourcesTable
        case .usageGraph: .usageGraph
        case .solarGraph: .solarGraph
        case .gasGraph: .gasGraph
        case .waterGraph: .waterGraph
        case .devicesDetailGraph: .devicesDetailGraph
        case .devicesGraph: .devicesGraph
        case .energySankey: .sankey
        case .gasSankey: .gasSankey
        case .waterSankey: .waterSankey
        case .powerSourcesGraph: .powerSourcesGraph
        case .powerSankey: .powerSankey
        case .waterFlowSankey: .waterFlowSankey
        case .gasFlowSankey: .gasFlowSankey
        case .compare, .gridBalance, .gauge, .gaugeGrid, .setupWizard: nil
        }
    }
}
