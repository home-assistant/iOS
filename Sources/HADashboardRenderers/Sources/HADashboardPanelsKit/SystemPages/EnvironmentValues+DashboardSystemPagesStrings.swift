import SwiftUI

private struct DashboardSystemPagesStringsKey: EnvironmentKey {
    static let defaultValue = DashboardSystemPagesStrings()
}

public extension EnvironmentValues {
    /// The words the pages of this folder say. English unless the host sets its translations here.
    var dashboardSystemPagesStrings: DashboardSystemPagesStrings {
        get { self[DashboardSystemPagesStringsKey.self] }
        set { self[DashboardSystemPagesStringsKey.self] = newValue }
    }
}
