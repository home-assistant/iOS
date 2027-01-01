import SwiftUI

private struct DashboardBarSubtitleKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

public extension EnvironmentValues {
    /// A line the native home's screens show under their title, or `nil` for none: where the host
    /// says what is true of every page at once, as that the server is out of reach.
    ///
    /// ``DashboardBarStyle`` draws it, so every screen that takes its bar from there shows it.
    var dashboardBarSubtitle: String? {
        get { self[DashboardBarSubtitleKey.self] }
        set { self[DashboardBarSubtitleKey.self] = newValue }
    }
}
