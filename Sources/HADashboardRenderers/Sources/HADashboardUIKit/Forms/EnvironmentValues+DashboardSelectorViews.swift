import SwiftUI

private struct DashboardSelectorViewsKey: EnvironmentKey {
    static let defaultValue = DashboardSelectorViews()
}

public extension EnvironmentValues {
    /// The fields of a form drawn by its host rather than by the form.
    var dashboardSelectorViews: DashboardSelectorViews {
        get { self[DashboardSelectorViewsKey.self] }
        set { self[DashboardSelectorViewsKey.self] = newValue }
    }
}
