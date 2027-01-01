import SwiftUI

private struct DashboardEnergyCardsKey: EnvironmentKey {
    static let defaultValue: DashboardEnergyCardRenderer? = nil
}

public extension EnvironmentValues {
    /// What draws the energy cards of the dashboard being drawn. `nil` says they are not
    /// available.
    var dashboardEnergyCards: DashboardEnergyCardRenderer? {
        get { self[DashboardEnergyCardsKey.self] }
        set { self[DashboardEnergyCardsKey.self] = newValue }
    }
}
