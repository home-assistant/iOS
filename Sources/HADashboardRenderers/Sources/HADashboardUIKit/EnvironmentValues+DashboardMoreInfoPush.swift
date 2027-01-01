import SwiftUI

private struct DashboardMoreInfoPushKey: EnvironmentKey {
    static let defaultValue: ((DashboardMoreInfoDestination) -> Void)? = nil
}

extension EnvironmentValues {
    /// Pushes a screen onto the stack of an entity's details. `nil` outside an entity's details.
    var dashboardMoreInfoPush: ((DashboardMoreInfoDestination) -> Void)? {
        get { self[DashboardMoreInfoPushKey.self] }
        set { self[DashboardMoreInfoPushKey.self] = newValue }
    }
}
