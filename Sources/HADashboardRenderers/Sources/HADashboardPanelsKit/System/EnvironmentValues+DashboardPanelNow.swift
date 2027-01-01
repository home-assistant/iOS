import SwiftUI

private struct DashboardPanelNowKey: EnvironmentKey {
    static let defaultValue: Date? = nil
}

public extension EnvironmentValues {
    /// The moment the system's pages count back from ("6 hours ago"): now, unless a preview or a
    /// test fixes it so what it draws does not change with the day it is drawn on.
    var dashboardPanelNow: Date? {
        get { self[DashboardPanelNowKey.self] }
        set { self[DashboardPanelNowKey.self] = newValue }
    }
}
