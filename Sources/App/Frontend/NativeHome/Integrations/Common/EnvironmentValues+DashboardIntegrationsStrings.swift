import HADashboardPanelsKit
import SwiftUI

private struct DashboardIntegrationsStringsKey: EnvironmentKey {
    static let defaultValue = DashboardIntegrationsStrings()
}

extension EnvironmentValues {
    /// The words the connectivity list and the integrations' panels say. English unless the host
    /// sets its translations here.
    var dashboardIntegrationsStrings: DashboardIntegrationsStrings {
        get { self[DashboardIntegrationsStringsKey.self] }
        set { self[DashboardIntegrationsStringsKey.self] = newValue }
    }
}
