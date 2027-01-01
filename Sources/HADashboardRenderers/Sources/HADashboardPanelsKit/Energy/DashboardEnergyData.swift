import HADashboardUIKit

/// What the energy dashboard was last read from: the statistics' changes over the stretch shown
/// (and the one it is compared with), their names and units, and the cost sensors of priced
/// sources.
struct DashboardEnergyData {
    var changes: EnergyChanges
    var compareChanges: EnergyChanges?
    var metadata: [String: (name: String?, unit: String?)]
    var info: HADashboardRuntimeKit.EnergyInfo
}
