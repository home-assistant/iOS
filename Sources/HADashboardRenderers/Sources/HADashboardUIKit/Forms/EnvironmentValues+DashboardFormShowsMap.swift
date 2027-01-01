import SwiftUI

private struct DashboardFormShowsMapKey: EnvironmentKey {
    static let defaultValue = true
}

public extension EnvironmentValues {
    /// Whether a form's location field draws its map. Its tiles come from Apple's servers, so what
    /// draws a form with no network, as the snapshot tests do, leaves the map out.
    var dashboardFormShowsMap: Bool {
        get { self[DashboardFormShowsMapKey.self] }
        set { self[DashboardFormShowsMapKey.self] = newValue }
    }
}
