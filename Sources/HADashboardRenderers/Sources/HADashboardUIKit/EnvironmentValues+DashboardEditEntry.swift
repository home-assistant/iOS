import SwiftUI

private struct DashboardEditEntryKey: EnvironmentKey {
    static let defaultValue: DashboardEditEntry? = nil
}

public extension EnvironmentValues {
    /// Opens the editor of the dashboard that is drawn. `nil` where there is none, or where the user
    /// may not edit it: the cards then do not offer it.
    var dashboardEditEntry: DashboardEditEntry? {
        get { self[DashboardEditEntryKey.self] }
        set { self[DashboardEditEntryKey.self] = newValue }
    }
}
