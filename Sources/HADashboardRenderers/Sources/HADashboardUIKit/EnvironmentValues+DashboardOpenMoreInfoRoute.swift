import SwiftUI

private struct DashboardOpenMoreInfoRouteKey: EnvironmentKey {
    static let defaultValue: ((DashboardMoreInfoRoute) -> Void)? = nil
}

extension EnvironmentValues {
    /// Opens one of the screens behind an entity's details, for a control inside the details
    /// that leads to one. `nil` outside an entity's details.
    var dashboardOpenMoreInfoRoute: ((DashboardMoreInfoRoute) -> Void)? {
        get { self[DashboardOpenMoreInfoRouteKey.self] }
        set { self[DashboardOpenMoreInfoRouteKey.self] = newValue }
    }
}
