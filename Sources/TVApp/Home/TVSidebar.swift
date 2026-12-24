import Shared

/// Which of the user's dashboards are tabs, as the frontend's sidebar has them.
enum TVSidebar {
    /// What the frontend calls the dashboard that has no address of its own.
    static let overview = "lovelace"

    /// The addresses of the dashboards, in the sidebar's order.
    static func dashboards(
        panels: HADashboardValue?,
        settings: [TVFrontendSetting: HADashboardValue]
    ) -> [String] {
        let chosen = SidebarEditor.defaultPanel(
            userCore: settings[.core],
            systemCore: settings[.systemCore],
            panels: panels
        )
        return SidebarEditor(
            panels: panels,
            userData: settings[.sidebar],
            // A server from before the home dashboard opens on the overview.
            defaultPanel: panels?[chosen] == nil ? overview : chosen
        ).visible.filter { $0.componentName == "lovelace" }.map(\.urlPath)
    }
}
