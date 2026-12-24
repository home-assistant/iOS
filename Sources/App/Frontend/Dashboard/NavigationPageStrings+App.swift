import Shared

extension NavigationPageStrings {
    /// What the pages a link can lead to are called in the user's language, from the app's
    /// translations: each as its own page is.
    static var app: NavigationPageStrings {
        var strings = NavigationPageStrings()
        strings.panelTitles = appPanelTitles
        strings.routeTitles = [
            .automation: L10n.NativeHome.Config.automationsTitle,
            .scene: L10n.NativeHome.Config.scenesTitle,
            .script: L10n.NativeHome.Config.scriptsTitle,
            .tools: L10n.NativeHome.System.toolsTitle,
            .integrations: L10n.NativeHome.Config.integrationsTitle,
            .devices: L10n.NativeHome.Config.devicesTitle,
            .entities: L10n.NativeHome.Config.entitiesTitle,
        ]
        strings.groupTitles = [
            .dashboards: L10n.NativeHome.Dashboards.Management.caption,
            .views: L10n.NativeHome.views,
            .apps: L10n.NativeHome.Apps.caption,
            .otherRoutes: L10n.NativeHome.Navigation.otherRoutes,
        ]
        strings.assist = L10n.NativeHome.Menu.assist
        return strings
    }

    /// The names of the built-in panels, by their address.
    static var appPanelTitles: [String: String] {
        [
            "home": L10n.NativeHome.Dashboards.Management.PanelTitles.home,
            "light": L10n.NativeHome.Dashboards.Management.PanelTitles.light,
            "security": L10n.NativeHome.Dashboards.Management.PanelTitles.security,
            "climate": L10n.NativeHome.Dashboards.Management.PanelTitles.climate,
            "energy": L10n.NativeHome.Dashboards.Management.PanelTitles.energy,
            "maintenance": L10n.NativeHome.Dashboards.Management.PanelTitles.maintenance,
            "map": L10n.NativeHome.Dashboards.Management.PanelTitles.map,
            "logbook": L10n.NativeHome.Dashboards.Management.PanelTitles.logbook,
            "history": L10n.NativeHome.Dashboards.Management.PanelTitles.history,
            "todo": L10n.NativeHome.Dashboards.Management.PanelTitles.todo,
            "calendar": L10n.NativeHome.Dashboards.Management.PanelTitles.calendar,
            "media-browser": L10n.NativeHome.Dashboards.Management.PanelTitles.mediaBrowser,
            "config": L10n.NativeHome.Dashboards.Management.PanelTitles.config,
            "profile": L10n.NativeHome.Dashboards.Management.PanelTitles.profile,
            "lovelace": L10n.NativeHome.Dashboards.Management.PanelTitles.lovelace,
        ]
    }
}
