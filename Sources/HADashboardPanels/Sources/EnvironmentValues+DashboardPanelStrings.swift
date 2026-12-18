import SwiftUI

private struct DashboardPanelStringsKey: EnvironmentKey {
    static let defaultValue = DashboardPanelStrings()
}

public extension EnvironmentValues {
    /// The words the pages say. English unless the host sets its translations here.
    var dashboardPanelStrings: DashboardPanelStrings {
        get { self[DashboardPanelStringsKey.self] }
        set { self[DashboardPanelStringsKey.self] = newValue }
    }
}
