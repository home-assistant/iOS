import SwiftUI

private struct DashboardSelectorSourcesKey: EnvironmentKey {
    static let defaultValue = DashboardSelectorSources()
}

public extension EnvironmentValues {
    /// What the fields of a form offer beyond the dashboard's context: labels, entries.
    var dashboardSelectorSources: DashboardSelectorSources {
        get { self[DashboardSelectorSourcesKey.self] }
        set { self[DashboardSelectorSourcesKey.self] = newValue }
    }
}
