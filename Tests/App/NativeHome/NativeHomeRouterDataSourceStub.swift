import Foundation
@testable import HomeAssistant
@testable import Shared

/// A home dashboard and a list of the user's own dashboards for the router to move between.
@MainActor
final class NativeHomeRouterDataSourceStub: NativeHomeRouterDataSource {
    var hasDashboard = true
    var isAdmin = true
    var overviewViewId: String? = "overview"
    /// The views of the home dashboard.
    var homeViews: Set<String> = ["overview", "areas-kitchen", "lights"]
    /// The user's dashboards, by their address, with their views. One with no views cannot be drawn.
    var dashboards: [String: [String]] = ["lovelace": ["rooms", "garden"], "generated": []]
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
        guard let urlPath = components.first else {
            return nil
        }
        if dashboards[urlPath] != nil {
            return .dashboard(urlPath: urlPath, viewPath: components.count > 1 ? components[1] : nil)
        }
        return (webPanels[urlPath] ?? DashboardWebPanel(address: address ?? "")).map(NativeDashboardLocation.web)
    }

    func userView(urlPath: String, viewPath: String?) -> HADashboardView? {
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
