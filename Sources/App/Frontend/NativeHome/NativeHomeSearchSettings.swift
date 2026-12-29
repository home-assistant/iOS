import HADashboardUIKit
import Shared

/// The entries of the settings as the search finds them: Home Assistant's pages, and the app's
/// own screens.
enum NativeHomeSearchSettings {
    /// What a setting's target says it is: one of Home Assistant's pages, or one of the app's.
    private static let homeAssistantPrefix = "home_assistant."
    private static let appPrefix = "app."

    /// The icon the frontend gives the blueprints.
    static let blueprintsIcon = MaterialDesignIcons.paletteSwatchIcon

    static func items(hass: HomeAssistantSnapshot) -> [DashboardSearchItem] {
        let pages = NativeSettingsPage.listedGroups(components: hass.components, isAdmin: hass.user?.isAdmin == true)
            .joined()
            .map { page in
                DashboardSearchItem(
                    kind: .setting,
                    target: .setting(homeAssistantPrefix + page.rawValue),
                    title: page.title,
                    secondary: L10n.Settings.NavigationBar.title,
                    keywords: [page.summary],
                    icon: page.icon
                )
            }
        // The blueprints have no entry of their own in the frontend's settings, where they are a tab
        // of the automations': the search finds their page by its name, for an administrator.
        let blueprints = hass.user?.isAdmin == true ? [DashboardSearchItem(
            kind: .setting,
            target: .page(AutomationsRoute.blueprints.address),
            title: FrontendStrings.uiPanelConfigBlueprintCaption,
            secondary: L10n.Settings.NavigationBar.title,
            keywords: [],
            icon: Self.blueprintsIcon
        )] : []
        // Help opens the documentation in a browser rather than a screen of its own, which a
        // search result cannot lead to.
        let appItems = ([SettingsItem.servers] + SettingsSection.allCases.flatMap(\.items))
            .filter { $0 != .help }
            .map { item in
                DashboardSearchItem(
                    kind: .setting,
                    target: .setting(appPrefix + item.rawValue),
                    title: item.title,
                    secondary: FrontendStrings.uiPanelConfigDashboardCompanionMain,
                    keywords: item.searchKeywords,
                    icon: item.materialIcon
                )
            }
        return pages + blueprints + appItems
    }

    /// The page of Home Assistant's a setting's target names.
    static func homeAssistantPage(_ id: String) -> ConfigDashboardPage? {
        guard id.hasPrefix(homeAssistantPrefix) else {
            return nil
        }
        return ConfigDashboardPage(rawValue: String(id.dropFirst(homeAssistantPrefix.count)))
    }

    /// The screen of the app's a setting's target names.
    static func appItem(_ id: String) -> SettingsItem? {
        guard id.hasPrefix(appPrefix) else {
            return nil
        }
        return SettingsItem(rawValue: String(id.dropFirst(appPrefix.count)))
    }
}
