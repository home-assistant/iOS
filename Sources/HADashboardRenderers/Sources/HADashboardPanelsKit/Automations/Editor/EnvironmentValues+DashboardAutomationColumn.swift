import SwiftUI

private struct DashboardAutomationColumnKey: EnvironmentKey {
    static let defaultValue: DashboardAutomationColumn? = nil
}

extension EnvironmentValues {
    /// The inspector's column a block's editor is in; `nil` where it has a navigation stack.
    var dashboardAutomationColumn: DashboardAutomationColumn? {
        get { self[DashboardAutomationColumnKey.self] }
        set { self[DashboardAutomationColumnKey.self] = newValue }
    }
}
