import Shared

/// What the router asks about the dashboards it moves between: which views there are, and where
/// an address of the frontend leads.
@MainActor
protocol NativeHomeRouterDataSource: AnyObject {
    /// Whether the home dashboard has been generated yet.
    var hasDashboard: Bool { get }
    /// The view the home dashboard opens on.
    var overviewViewId: String? { get }
    /// Where the frontend is expected to open at launch, before it has loaded and said so.
    var launchPath: String? { get }

    /// Whether the home dashboard has a view at a path.
    func hasView(atPath viewPath: String) -> Bool
    /// Where an address of the frontend is, when that is a dashboard the app may be able to draw.
    func location(forFrontendPath frontendPath: String?) -> NativeDashboardLocation?
    /// The view of one of the user's dashboards at an address, when it is one the app draws.
    func userView(urlPath: String, viewPath: String?) -> HADashboardView?
    func isDashboardLoaded(urlPath: String) -> Bool
    func loadDashboard(urlPath: String) async
}
