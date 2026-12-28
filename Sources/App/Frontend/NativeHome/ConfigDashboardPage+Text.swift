import Shared

extension ConfigDashboardPage {
    /// What the page is called in the list of settings.
    var title: String {
        switch self {
        case .cloud: FrontendStrings.uiPanelConfigCloudAccountOnboardingHaCloudTitle
        case .devices: FrontendStrings.uiPanelConfigDashboardDevicesMain
        case .automations: FrontendStrings.uiPanelConfigDashboardAutomationsMain
        case .areas: FrontendStrings.uiPanelConfigDashboardAreasMain
        case .apps: FrontendStrings.uiPanelConfigDashboardAppsMain
        case .marketplace: L10n.NativeHome.Settings.Page.Marketplace.title
        case .dashboards: FrontendStrings.uiPanelConfigDashboardDashboardsMain
        case .connectivity: FrontendStrings.uiPanelConfigDashboardConnectivityMain
        case .voiceAssistants: FrontendStrings.uiPanelConfigDashboardVoiceAssistantsMain
        case .people: FrontendStrings.uiPanelConfigDashboardPeopleMain
        case .system: FrontendStrings.uiPanelConfigDashboardSystemMain
        case .tools: FrontendStrings.uiPanelConfigDashboardToolsMain
        case .about: FrontendStrings.uiPanelConfigDashboardAboutMain
        }
    }

    /// The line about the page under its name.
    var summary: String {
        switch self {
        case .cloud: FrontendStrings.uiPanelConfigCloudDescriptionFeatures
        case .devices: FrontendStrings.uiPanelConfigDashboardDevicesSecondary
        case .automations: FrontendStrings.uiPanelConfigDashboardAutomationsSecondary
        case .areas: FrontendStrings.uiPanelConfigDashboardAreasSecondary
        case .apps: FrontendStrings.uiPanelConfigDashboardAppsSecondary
        case .marketplace: FrontendStrings.uiPanelConfigDashboardMarketplaceSecondary
        case .dashboards: FrontendStrings.uiPanelConfigDashboardDashboardsSecondary
        case .connectivity: FrontendStrings.uiPanelConfigDashboardConnectivitySecondary
        case .voiceAssistants: FrontendStrings.uiPanelConfigDashboardVoiceAssistantsSecondary
        case .people: FrontendStrings.uiPanelConfigDashboardPeopleSecondary
        case .system: FrontendStrings.uiPanelConfigDashboardSystemSecondary
        case .tools: FrontendStrings.uiPanelConfigDashboardToolsSecondary
        case .about: FrontendStrings.uiPanelConfigDashboardAboutSecondary
        }
    }

    /// Whether a search finds the page: by its name, or by what it is about.
    func matches(searchQuery: String) -> Bool {
        let query = searchQuery.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else {
            return true
        }
        return title.localizedStandardContains(query) || summary.localizedStandardContains(query)
    }
}
