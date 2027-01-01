import SwiftUI

private struct DashboardCardMoverKey: EnvironmentKey {
    static let defaultValue: DashboardCardMover? = nil
}

public extension EnvironmentValues {
    /// Moves the cards of the view on the screen. `nil` where the user may not edit it.
    var dashboardCardMover: DashboardCardMover? {
        get { self[DashboardCardMoverKey.self] }
        set { self[DashboardCardMoverKey.self] = newValue }
    }
}
