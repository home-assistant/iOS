import Foundation
import Shared

/// Reads and writes the frontend paths of the built-in home dashboard: `/home`, `/home/overview`,
/// `/home/areas-kitchen`.
///
/// The web frontend stays the one that knows where the user is. The native home covers it while it
/// is on one of these paths, and turns a path into the view to show.
enum NativeHomePath {
    /// The URL path of the home panel, which every server that has the home dashboard registers
    /// it under.
    static let panel = "home"
    /// The view the home dashboard opens on.
    static let overview = "overview"

    /// The view of the home dashboard a frontend path shows, or `nil` when the path is not in the
    /// home dashboard at all.
    ///
    /// - Parameter frontendPath: the path of the page the frontend is on, without query or fragment.
    static func viewPath(forFrontendPath frontendPath: String?) -> String? {
        guard let frontendPath else {
            return nil
        }
        let components = frontendPath.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        guard components.first == panel else {
            // A summary's panel is a view of the native home, named after the panel.
            if components.count == 1, HADashboardStrategyResolver.summaryPanels.contains(components[0]) {
                return components[0]
            }
            return nil
        }
        return components.count > 1 ? components[1] : overview
    }

    /// The frontend path of a view of the home dashboard.
    static func frontendPath(forViewPath viewPath: String) -> String {
        if HADashboardStrategyResolver.summaryPanels.contains(viewPath) {
            return "/\(viewPath)"
        }
        return viewPath == overview ? "/\(panel)" : "/\(panel)/\(viewPath)"
    }

    /// The view a `navigate` action leads to when it stays inside the home dashboard, or `nil`
    /// when it leaves for another page of the frontend.
    ///
    /// A path without a leading slash names a view of the dashboard it is in (`areas-kitchen`,
    /// `media-players?historyBack=1`); one with a slash is a frontend path.
    static func viewPath(forNavigationPath navigationPath: String) -> String? {
        let path = navigationPath.split(separator: "?", maxSplits: 1).first.map(String.init) ?? navigationPath
        if path.hasPrefix("/") {
            return viewPath(forFrontendPath: path)
        }
        return path.isEmpty ? nil : path
    }

    // MARK: - Routes of a navigation stack

    /// A view of one of the user's dashboards as an element of a native stack's path. Views of
    /// the home dashboard are their own path there; these are told apart by their leading slash.
    static func route(urlPath: String, viewId: String) -> String {
        "/\(urlPath)/\(viewId)"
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
