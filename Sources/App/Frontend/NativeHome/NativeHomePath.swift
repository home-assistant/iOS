import Foundation
import Shared

/// Reads and writes the addresses of the built-in home dashboard: `/home`, `/home/overview`,
/// `/home/areas-kitchen`.
///
/// A page of the server's is named by the address the frontend gives it, which is what links,
/// notifications and the server's own list of pages use. The native home turns an address into
/// the view to show.
enum NativeHomePath {
    /// The URL path of the home panel, which every server that has the home dashboard registers
    /// it under.
    static let panel = "home"
    /// The view the home dashboard opens on.
    static let overview = "overview"

    /// The view of the home dashboard an address shows, or `nil` when the address is not in the
    /// home dashboard at all.
    ///
    /// - Parameter address: the address of a page, without query or fragment.
    static func viewPath(forAddress address: String?) -> String? {
        guard let address else {
            return nil
        }
        let components = address.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        guard components.first == panel else {
            // A summary's panel is a view of the native home, named after the panel.
            if components.count == 1, HADashboardStrategyResolver.summaryPanels.contains(components[0]) {
                return components[0]
            }
            return nil
        }
        return components.count > 1 ? components[1] : overview
    }

    /// The address of a view of the home dashboard.
    static func address(forViewPath viewPath: String) -> String {
        if HADashboardStrategyResolver.summaryPanels.contains(viewPath) {
            return "/\(viewPath)"
        }
        return viewPath == overview ? "/\(panel)" : "/\(panel)/\(viewPath)"
    }

    /// The view a `navigate` action leads to when it stays inside the home dashboard, or `nil`
    /// when it leaves for another page of the server's.
    ///
    /// A path without a leading slash names a view of the dashboard it is in (`areas-kitchen`,
    /// `media-players?historyBack=1`); one with a slash is an address.
    static func viewPath(forNavigationPath navigationPath: String) -> String? {
        let path = navigationPath.split(separator: "?", maxSplits: 1).first.map(String.init) ?? navigationPath
        if path.hasPrefix("/") {
            return viewPath(forAddress: path)
        }
        return path.isEmpty ? nil : path
    }

    /// What the paths of the home dashboard's views of areas start with.
    static let areaViewPrefix = "areas-"

    /// The area a view of the home dashboard is of, or `nil` for a view that is not an area's.
    static func areaId(forViewPath viewPath: String) -> String? {
        viewPath.hasPrefix(areaViewPrefix) ? String(viewPath.dropFirst(areaViewPrefix.count)) : nil
    }

    // MARK: - Routes of a navigation stack

    /// A view of one of the user's dashboards as an element of a native stack's path. Views of
    /// the home dashboard are their own path there; these are told apart by their leading slash.
    ///
    /// - Parameter viewId: the view's path or index; `nil` for the dashboard's first view.
    static func route(urlPath: String, viewId: String?) -> String {
        viewId.map { "/\(urlPath)/\($0)" } ?? "/\(urlPath)"
    }

    /// Whether an element of a native stack's path is a view of one of the user's dashboards.
    static func isDashboardRoute(_ route: String) -> Bool {
        route.hasPrefix("/")
    }

    /// The dashboard and view a route names, or `nil` for a view of the home dashboard.
    static func dashboardLocation(forRoute route: String) -> (urlPath: String, viewPath: String?)? {
        guard isDashboardRoute(route) else {
            return nil
        }
        let components = route.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        guard let urlPath = components.first else {
            return nil
        }
        return (urlPath, components.count > 1 ? components[1] : nil)
    }
}
