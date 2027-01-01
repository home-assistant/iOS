import SwiftUI

private struct DashboardIsObscuredKey: EnvironmentKey {
    static let defaultValue = false
}

public extension EnvironmentValues {
    /// True while a dashboard is kept in place but out of sight, behind something of the web
    /// frontend's. Its cards are then not there for assistive technologies either.
    ///
    /// The flag is read by the dashboard's own content: hiding the navigation stack around it from
    /// outside does not reach the views the stack hosts.
    var dashboardIsObscured: Bool {
        get { self[DashboardIsObscuredKey.self] }
        set { self[DashboardIsObscuredKey.self] = newValue }
    }
}
