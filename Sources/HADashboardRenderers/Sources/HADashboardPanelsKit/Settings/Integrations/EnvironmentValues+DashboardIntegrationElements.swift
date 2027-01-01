import SwiftUI

private struct DashboardIntegrationElementsKey: EnvironmentKey {
    static var defaultValue: DashboardIntegrationElements { DashboardIntegrationElements() }
}

public extension EnvironmentValues {
    /// What the integrations with a panel of their own add to an integration's page and to a
    /// device's page. Nothing by default.
    var dashboardIntegrationElements: DashboardIntegrationElements {
        get { self[DashboardIntegrationElementsKey.self] }
        set { self[DashboardIntegrationElementsKey.self] = newValue }
    }
}
