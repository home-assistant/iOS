#if !os(macOS)
import Foundation
import Shared

/// A page of a dashboard the car can show: one view of the home dashboard or of one of the user's.
enum CarPlayDashboardPage: Hashable {
    /// A view of the built-in home dashboard: its overview, an area, or a summary (lights, climate).
    case home(viewPath: String)
    /// A view of one of the user's dashboards, by its path or index. `nil` is its first one.
    case dashboard(urlPath: String, viewPath: String?)

    /// The page a tab opens on.
    init(tab: CarPlayDashboardTab) {
        self = tab.isHome
            ? .home(viewPath: NativeHomePath.overview)
            : .dashboard(urlPath: tab.path, viewPath: nil)
    }

    /// The page a card on this page leads to, or `nil` when it isn't one of a dashboard.
    ///
    /// - Parameters:
    ///   - navigationPath: a view of the same dashboard (`areas-kitchen`), or an address
    ///     (`/lovelace/kitchen?edit=0`).
    ///   - isDashboard: whether an address belongs to one of the user's dashboards.
    func destination(navigationPath: String, isDashboard: (String) -> Bool) -> CarPlayDashboardPage? {
        let path = navigationPath.split(whereSeparator: { $0 == "?" || $0 == "#" }).first.map(String.init) ?? ""
        guard !path.isEmpty else { return nil }
        guard path.hasPrefix("/") else {
            switch self {
            case .home:
                return .home(viewPath: path)
            case let .dashboard(urlPath, _):
                return .dashboard(urlPath: urlPath, viewPath: path)
            }
        }
        if let viewPath = NativeHomePath.viewPath(forAddress: path) {
            return CarPlayTab.home.isAvailable ? .home(viewPath: viewPath) : nil
        }
        let components = path.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        guard let urlPath = components.first, isDashboard(urlPath) else { return nil }
        return .dashboard(urlPath: urlPath, viewPath: components.count > 1 ? components[1] : nil)
    }
}
#endif
