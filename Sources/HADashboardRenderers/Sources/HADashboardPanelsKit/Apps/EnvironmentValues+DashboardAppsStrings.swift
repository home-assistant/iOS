import SwiftUI

private struct DashboardAppsStringsKey: EnvironmentKey {
    static let defaultValue = DashboardAppsStrings()
}

public extension EnvironmentValues {
    /// The words the Apps pages say. English unless the host sets its translations here.
    var dashboardAppsStrings: DashboardAppsStrings {
        get { self[DashboardAppsStringsKey.self] }
        set { self[DashboardAppsStringsKey.self] = newValue }
    }
}
