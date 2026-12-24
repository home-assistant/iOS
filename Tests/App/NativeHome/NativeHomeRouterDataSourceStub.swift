import Foundation
@testable import HomeAssistant
@testable import Shared

/// A home dashboard and a list of the user's own dashboards for the router to move between.
@MainActor
final class NativeHomeRouterDataSourceStub: NativeHomeRouterDataSource {
    var hasDashboard = true
    var isAdmin = true
    var overviewViewId: String? = "overview"
    var knowsThePages = true
    /// The views of the home dashboard.
    var homeViews: Set<String> = ["overview", "areas-kitchen", "lights"]
    /// The user's dashboards, by their address, with their views. One with no views cannot be drawn.
    var dashboards: [String: [String]] = ["lovelace": ["rooms", "garden"], "generated": [], "places": []]
    /// The dashboards that are the user's to fill: they have no views yet.
    var emptyDashboards: Set<String> = []
    /// The built-in pages the server has, by their panel.
    var builtInPages: [String: NativeDashboardLocation] = [
        "energy": .energy, "history": .history, "logbook": .logbook, "todo": .todo, "profile": .profile,
    ]
    /// The dashboards that turn out to be the map once they are read.
    var maps: Set<String> = ["places"]
    /// The pages that are a web page and stay one, by their address.
    var webPanels: [String: DashboardWebPanel] = ["grafana": .webpage(url: "https://grafana.example")]
    private(set) var loaded: Set<String> = []

    func hasView(atPath viewPath: String) -> Bool {
        homeViews.contains(viewPath)
    }

    func location(forAddress address: String?) -> NativeDashboardLocation? {
        if let viewPath = NativeHomePath.viewPath(forAddress: address) {
            return .home(viewPath: viewPath)
        }
        let components = (address ?? "").split(separator: "/").map(String.init)
        guard let urlPath = components.first?.split(separator: "?").first.map(String.init) else {
            return nil
        }
        if let page = builtInPages[urlPath] {
            return page
        }
        if dashboards[urlPath] != nil {
            if maps.contains(urlPath), loaded.contains(urlPath) {
                return .map
            }
            return .dashboard(urlPath: urlPath, viewPath: components.count > 1 ? components[1] : nil)
        }
        return (webPanels[urlPath] ?? DashboardWebPanel(address: address ?? "")).map(NativeDashboardLocation.web)
    }

    func hasNoViews(urlPath: String) -> Bool {
        loaded.contains(urlPath) && emptyDashboards.contains(urlPath)
    }

    func shownView(urlPath: String, viewPath: String?) -> HADashboardView? {
        guard loaded.contains(urlPath), let views = dashboards[urlPath],
              let path = viewPath ?? views.first, views.contains(path) else {
            return nil
        }
        return HADashboardParser.view(from: ["path": .string(path)])
    }

    func isDashboardLoaded(urlPath: String) -> Bool {
        loaded.contains(urlPath)
    }

    func loadDashboard(urlPath: String) async {
        loaded.insert(urlPath)
    }
}
