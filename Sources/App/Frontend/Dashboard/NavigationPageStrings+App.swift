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
            .integrations: FrontendStrings.uiPanelConfigCloudAccountIntegrations,
            .devices: FrontendStrings.uiPanelConfigLorawanDevices,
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
            "home": FrontendStrings.uiPanelConfigEnergyCustomiseGroupsOverview,
            "light": FrontendStrings.uiPanelLovelaceEditorFeaturesTypesAreaControlsControlsOptionsLight,
            "security": FrontendStrings.uiPanelLovelaceStrategyAreasGroupsSecurity,
            "climate": FrontendStrings.uiPanelLovelaceStrategyAreasGroupsClimate,
            "energy": FrontendStrings.uiPanelConfigEnergyGridDialogEnergy,
            "maintenance": FrontendStrings.uiPanelLovelaceStrategyHomeSummaryListMaintenance,
            "map": FrontendStrings.uiPanelLovelaceEditorCardMapName,
            "logbook": FrontendStrings.uiPanelLovelaceEditorCardLogbookName,
            "history": FrontendStrings.uiPanelConfigBackupDataHistory,
            "todo": FrontendStrings.panelTodo,
            "calendar": FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeCalendarLabel,
            "media-browser": FrontendStrings.uiPanelConfigBackupDataMedia,
            "config": FrontendStrings.uiPanelConfigAutomationPickerShowSettings,
            "profile": FrontendStrings.panelProfile,
            "lovelace": FrontendStrings.panelStates,
        ]
    }
}
