import SwiftUI

private struct DashboardViewColumnsKey: EnvironmentKey {
    static let defaultValue: Int? = nil
}

public extension EnvironmentValues {
    /// How many columns of sections the dashboard view being drawn has room for: one on a phone,
    /// more on a wide screen. `view_columns` visibility conditions are checked against it.
    ///
    /// `nil` outside a laid-out view, which lets every such condition through.
    var dashboardViewColumns: Int? {
        get { self[DashboardViewColumnsKey.self] }
        set { self[DashboardViewColumnsKey.self] = newValue }
    }
}
