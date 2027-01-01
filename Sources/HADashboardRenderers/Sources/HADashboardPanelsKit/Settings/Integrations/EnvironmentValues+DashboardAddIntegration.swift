import SwiftUI

private struct DashboardAddIntegrationKey: EnvironmentKey {
    static var defaultValue: DashboardAddIntegrationAction? { nil }
}

public extension EnvironmentValues {
    /// The host's "Add integration" page. With none, only the flow of an integration that is named
    /// is run.
    var dashboardAddIntegration: DashboardAddIntegrationAction? {
        get { self[DashboardAddIntegrationKey.self] }
        set { self[DashboardAddIntegrationKey.self] = newValue }
    }
}
