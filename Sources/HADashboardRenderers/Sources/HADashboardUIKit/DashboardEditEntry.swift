import SwiftUI

/// The way from a card to the editor of the dashboard it is on. The app sets it, with
/// ``SwiftUI/EnvironmentValues/dashboardEditEntry``, where the user may edit that dashboard.
public struct DashboardEditEntry {
    /// What the menu of a card calls it.
    public let title: String
    private let open: @MainActor () -> Void

    public init(title: String, open: @escaping @MainActor () -> Void) {
        self.title = title
        self.open = open
    }

    @MainActor
    public func callAsFunction() {
        open()
    }
}
