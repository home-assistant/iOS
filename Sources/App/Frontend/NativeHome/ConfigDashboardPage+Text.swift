import Shared

extension ConfigDashboardPage {
    /// What the page is called in the list of settings.
    var title: String {
        switch self {
        case .cloud: L10n.NativeHome.Settings.Page.Cloud.title
        case .devices: L10n.NativeHome.Settings.Page.Devices.title
        case .automations: L10n.NativeHome.Settings.Page.Automations.title
        case .areas: L10n.NativeHome.Settings.Page.Areas.title
        case .apps: L10n.NativeHome.Settings.Page.Apps.title
        case .marketplace: L10n.NativeHome.Settings.Page.Marketplace.title
        case .dashboards: L10n.NativeHome.Settings.Page.Dashboards.title
        case .connectivity: L10n.NativeHome.Settings.Page.Connectivity.title
        case .voiceAssistants: L10n.NativeHome.Settings.Page.VoiceAssistants.title
        case .people: L10n.NativeHome.Settings.Page.People.title
        case .system: L10n.NativeHome.Settings.Page.System.title
        case .tools: L10n.NativeHome.Settings.Page.Tools.title
        case .about: L10n.NativeHome.Settings.Page.About.title
        }
    }

    /// The line about the page under its name.
    var summary: String {
        switch self {
        case .cloud: L10n.NativeHome.Settings.Page.Cloud.description
        case .devices: L10n.NativeHome.Settings.Page.Devices.description
        case .automations: L10n.NativeHome.Settings.Page.Automations.description
        case .areas: L10n.NativeHome.Settings.Page.Areas.description
        case .apps: L10n.NativeHome.Settings.Page.Apps.description
        case .marketplace: L10n.NativeHome.Settings.Page.Marketplace.description
        case .dashboards: L10n.NativeHome.Settings.Page.Dashboards.description
        case .connectivity: L10n.NativeHome.Settings.Page.Connectivity.description
        case .voiceAssistants: L10n.NativeHome.Settings.Page.VoiceAssistants.description
        case .people: L10n.NativeHome.Settings.Page.People.description
        case .system: L10n.NativeHome.Settings.Page.System.description
        case .tools: L10n.NativeHome.Settings.Page.Tools.description
        case .about: L10n.NativeHome.Settings.Page.About.description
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
