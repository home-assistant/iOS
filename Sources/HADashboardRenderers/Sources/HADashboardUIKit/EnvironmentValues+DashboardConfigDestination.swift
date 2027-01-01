import SwiftUI

private struct DashboardConfigDestinationKey: EnvironmentKey {
    static let defaultValue = DashboardConfigDestination.none
}

public extension EnvironmentValues {
    /// Where the rows that lead to a page of the server's settings go, which the host sets.
    var dashboardConfigDestination: DashboardConfigDestination {
        get { self[DashboardConfigDestinationKey.self] }
        set { self[DashboardConfigDestinationKey.self] = newValue }
    }
}
