import SwiftUI

private struct DashboardsStringsKey: EnvironmentKey {
    static let defaultValue = DashboardsStrings()
}

public extension EnvironmentValues {
    /// The words the dashboards slice's pages say. English unless the host sets its translations
    /// here.
    var dashboardsStrings: DashboardsStrings {
        get { self[DashboardsStringsKey.self] }
        set { self[DashboardsStringsKey.self] = newValue }
    }
}
