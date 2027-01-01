#if os(tvOS)
/// What the energy cards of one collection were last read from: how much the meters grew by over the
/// stretch, and over the one it is compared with.
struct TVEnergyData {
    var changes: EnergyChanges
    var compareChanges: EnergyChanges?
    var metadata: [String: DashboardStatisticMetadata]
    var info: EnergyInfo

    /// The unit the meters of a kind are read in.
    func unit(of statistics: [String], fallback: String) -> String {
        statistics.first.flatMap { metadata[$0]?.unit } ?? fallback
    }
}
#endif
