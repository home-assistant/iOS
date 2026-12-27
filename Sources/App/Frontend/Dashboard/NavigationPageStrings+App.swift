import Shared

extension NavigationPageStrings {
    /// What the pages a link can lead to are called in the user's language, from the app's
    /// translations: each as its own page is.
    static var app: NavigationPageStrings {
        var strings = NavigationPageStrings()
        strings.panelTitles = appPanelTitles
        strings.routeTitles = [
            .automation: FrontendStrings.uiPanelConfigDevicesAutomationAutomationsHeading,
            .scene: FrontendStrings.uiPanelConfigDevicesSceneScenesHeading,
            .script: FrontendStrings.uiPanelConfigDevicesScriptScriptsHeading,
            .tools: FrontendStrings.uiPanelConfigDashboardToolsMain,
            .integrations: FrontendStrings.uiPanelConfigIntegrationsCaption,
            .devices: FrontendStrings.uiPanelConfigDevicesCaption,
            .entities: FrontendStrings.uiPanelConfigDevicesEntitiesEntities,
        ]
        strings.groupTitles = [
            .dashboards: FrontendStrings.uiPanelConfigLovelaceDashboardsCaption,
            .views: FrontendStrings.uiComponentsNavigationPickerViews,
            .apps: FrontendStrings.uiPanelConfigAppsCaption,
            .otherRoutes: FrontendStrings.uiComponentsNavigationPickerOtherRoutes,
        ]
        strings.assist = FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist
        return strings
    }

    /// The names of the built-in panels, by their address.
    static var appPanelTitles: [String: String] {
        [
            "home": FrontendStrings.panelHome,
            "light": FrontendStrings.panelLight,
            "security": FrontendStrings.panelSecurity,
            "climate": FrontendStrings.panelClimate,
            "energy": FrontendStrings.panelEnergy,
            "maintenance": FrontendStrings.panelMaintenance,
            "map": FrontendStrings.panelMap,
            "logbook": FrontendStrings.panelLogbook,
            "history": FrontendStrings.panelHistory,
            "todo": FrontendStrings.panelTodo,
            "calendar": FrontendStrings.panelCalendar,
            "media-browser": FrontendStrings.panelMediaBrowser,
            "config": FrontendStrings.panelConfig,
            "profile": FrontendStrings.panelProfile,
            "lovelace": FrontendStrings.panelStates,
        ]
    }
}
