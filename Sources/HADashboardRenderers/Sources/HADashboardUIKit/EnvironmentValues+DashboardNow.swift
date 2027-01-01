import SwiftUI

private struct DashboardNowKey: EnvironmentKey {
    static let defaultValue: Date? = nil
}

public extension EnvironmentValues {
    /// The moment the cards that show the past count back from: a history graph's last hours, a
    /// statistic's period. `nil`, the default, for the clock's; a preview or a snapshot test fixes
    /// it so that what it draws does not move with the day it runs on.
    var dashboardNow: Date? {
        get { self[DashboardNowKey.self] }
        set { self[DashboardNowKey.self] = newValue }
    }
}
