import SwiftUI

private struct DashboardBrandIconsKey: EnvironmentKey {
    static let defaultValue: DashboardBrandIcons? = nil
}

public extension EnvironmentValues {
    /// Where the integrations' icons come from. The public brands site alone unless the host
    /// sets its server's here, which also has the icons custom integrations ship themselves.
    var dashboardBrandIcons: DashboardBrandIcons? {
        get { self[DashboardBrandIconsKey.self] }
        set { self[DashboardBrandIconsKey.self] = newValue }
    }
}
