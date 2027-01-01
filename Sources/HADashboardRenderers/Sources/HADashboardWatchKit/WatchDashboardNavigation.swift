#if os(watchOS)
import SwiftUI

/// Which pages a watch can open, for the dashboards not to offer the others.
public struct WatchDashboardNavigation {
    /// Whether there is a page at a path a card leads to: a view of the dashboard it is on, or an address.
    public var canOpen: (_ path: String) -> Bool

    public init(canOpen: @escaping (_ path: String) -> Bool = { _ in true }) {
        self.canOpen = canOpen
    }

    /// Whether an action does anything on a watch.
    func isAvailable(_ action: HADashboardAction?) -> Bool {
        switch action?.unconfirmed {
        case let .navigate(path, _): canOpen(path)
        case .moreInfo, .toggle, .performAction, .assist: true
        case nil, .some(.none), .url, .fireDomEvent, .unknown, .confirmed: false
        }
    }
}

public extension EnvironmentValues {
    @Entry var watchDashboardNavigation = WatchDashboardNavigation()
}
#endif
