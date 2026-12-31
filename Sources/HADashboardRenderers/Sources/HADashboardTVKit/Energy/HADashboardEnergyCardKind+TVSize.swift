#if os(tvOS)
extension HADashboardEnergyCardKind {
    /// How many of the screen's columns the card takes when nothing says so.
    var tvColumns: Int {
        switch self {
        case .energyDateSelection, .energyCompare, .energySankey:
            TVDashboardMetrics.columns
        case .energySolarConsumedGauge, .energySelfSufficiencyGauge, .energyGridNeutralityGauge,
             .energyCarbonConsumedGauge:
            TVDashboardMetrics.sectionColumns / 2
        default:
            TVDashboardMetrics.sectionColumns
        }
    }

    /// Whether it shows what the live meters read, whatever the period.
    var isOfNow: Bool {
        self == .powerSankey || self == .waterFlowSankey || self == .gasFlowSankey
    }
}
#endif
