import Shared

/// What the router asks about the dashboards it moves between: which views there are, and where
/// an address leads.
@MainActor
protocol NativeHomeRouterDataSource: AnyObject {
    /// Whether the home dashboard has been generated yet.
    var hasDashboard: Bool { get }
    /// The view the home dashboard opens on.
    var overviewViewId: String? { get }
    /// Whether the server's pages are known, from the server or from last time: until they are,
    /// an address cannot be told apart from one the app does not draw.
    var knowsThePages: Bool { get }

    /// Whether the home dashboard has a view at a path.
    func hasView(atPath viewPath: String) -> Bool
    /// Where an address is, when that is a dashboard the app may be able to draw.
    func location(forAddress address: String?) -> NativeDashboardLocation?
    /// The view a page of one of the user's dashboards shows, when it is one the app draws.
    func shownView(urlPath: String, viewPath: String?) -> HADashboardView?
    /// Whether one of the user's dashboards has been read and has no views yet.
    func hasNoViews(urlPath: String) -> Bool
    func isDashboardLoaded(urlPath: String) -> Bool
    func loadDashboard(urlPath: String) async
    /// Whether the user may see Home Assistant's settings, which the system's pages are part of.
    var isAdmin: Bool { get }
}
