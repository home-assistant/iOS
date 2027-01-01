import SwiftUI

private struct DashboardStatusMessageKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

public extension EnvironmentValues {
    /// What a dashboard is waiting for while what it draws is not current: saved from the last
    /// launch, with the server still to answer. `nil` when it is current.
    ///
    /// While it is set, a dashboard is drawn without colour. The words are the host's to show,
    /// in its bar beside a spinner or to assistive technologies: the dashboard puts nothing above
    /// its content, which would move the grid when it went.
    var dashboardStatusMessage: String? {
        get { self[DashboardStatusMessageKey.self] }
        set { self[DashboardStatusMessageKey.self] = newValue }
    }
}
