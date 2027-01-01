import HADashboardUIKit

/// What the statistics of an energy collection were read for.
struct DashboardEnergyLoadKey: Equatable {
    let range: EnergyDateRange
    let isComparing: Bool
    /// What is measured: another configuration refers to other statistics.
    let preferences: EnergyDashboardPreferences
}
