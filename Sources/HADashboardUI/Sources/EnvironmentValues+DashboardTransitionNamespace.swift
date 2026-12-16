import SwiftUI

private struct DashboardTransitionNamespaceKey: EnvironmentKey {
    static let defaultValue: Namespace.ID? = nil
}

public extension EnvironmentValues {
    /// The namespace a dashboard's cards and badges are transition sources in, for whatever a tap
    /// on one presents to grow out of it. `nil` where nothing presents that way.
    var dashboardTransitionNamespace: Namespace.ID? {
        get { self[DashboardTransitionNamespaceKey.self] }
        set { self[DashboardTransitionNamespaceKey.self] = newValue }
    }
}
