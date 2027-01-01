import SwiftUI

private struct DashboardBarHasLeadingItemsKey: EnvironmentKey {
    static let defaultValue = false
}

public extension EnvironmentValues {
    /// Whether the host puts buttons at the leading edge of the screens' bars, as the one that
    /// closes a sheet.
    ///
    /// ``DashboardBarStyle`` then centers the title: a large one takes the leading edge for
    /// itself, and moves the buttons that ask for it to the trailing one.
    var dashboardBarHasLeadingItems: Bool {
        get { self[DashboardBarHasLeadingItemsKey.self] }
        set { self[DashboardBarHasLeadingItemsKey.self] = newValue }
    }
}
