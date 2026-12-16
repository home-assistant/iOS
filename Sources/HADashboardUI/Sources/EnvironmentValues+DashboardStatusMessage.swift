import SwiftUI

private struct DashboardStatusMessageKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

public extension EnvironmentValues {
    /// A line a dashboard shows above its content while what it draws is not current: saved from
    /// the last launch, with the server still to answer. `nil` when it is.
    var dashboardStatusMessage: String? {
        get { self[DashboardStatusMessageKey.self] }
        set { self[DashboardStatusMessageKey.self] = newValue }
    }
}
