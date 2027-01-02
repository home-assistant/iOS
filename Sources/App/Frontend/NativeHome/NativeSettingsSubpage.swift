import HADashboardPanelsKit
import HADashboardUIKit
import Shared

/// A page of Home Assistant's settings that is reached from one of the pages its first screen
/// lists, and that a search finds by its own name: what the frontend's quick search finds of its
/// `configSections` besides that first screen.
enum NativeSettingsSubpage: Hashable, CaseIterable {
    case devices
    case entities
    case helpers
    case scenes
    case scripts
    case blueprints
    case labels
    case zones
    case tags
    case users
    case energy
    case dhcp
    case ssdp
    case zeroconf
    /// One of the pages the system's page lists.
    case system(SystemSettingsPage)

    static let allCases: [NativeSettingsSubpage] = [
        .devices, .entities, .helpers, .scenes, .scripts, .blueprints, .labels, .zones, .tags, .users,
    ] + SystemSettingsPage.allCases.map(NativeSettingsSubpage.system) + [.energy, .dhcp, .ssdp, .zeroconf]

    /// The page's address on the server.
    var address: String {
        switch self {
        case .devices: NativeConfigPage.devices.address
        case .entities: NativeConfigPage.entities.address
        case .helpers: NativeConfigPage.helpers.address
        case .scenes: NativeConfigPage.scenes.address
        case .scripts: NativeConfigPage.scripts.address
        case .blueprints: AutomationsRoute.blueprints.address
        case .labels: RegistriesRoute.labels.address
        case .zones: RegistriesRoute.zones.address
        case .tags: RegistriesRoute.tags.address
        case .users: RegistriesRoute.users.address
        case .energy: "/config/energy"
        case .dhcp: "/config/dhcp"
        case .ssdp: "/config/ssdp"
        case .zeroconf: "/config/zeroconf"
        case let .system(page): page.path
        }
    }

    /// What the page is called, as its own bar says.
    var title: String {
        switch self {
        case .devices: FrontendStrings.uiPanelConfigDevicesCaption
        case .entities: FrontendStrings.uiPanelConfigDevicesEntitiesEntities
        case .helpers: FrontendStrings.uiPanelConfigHelpersCaption
        case .scenes: FrontendStrings.uiPanelConfigDevicesSceneScenesHeading
        case .scripts: FrontendStrings.uiPanelConfigDevicesScriptScriptsHeading
        case .blueprints: FrontendStrings.uiPanelConfigBlueprintCaption
        case .labels: FrontendStrings.uiPanelConfigLabelsCaption
        case .zones: FrontendStrings.uiPanelConfigZoneCaption
        case .tags: FrontendStrings.uiPanelConfigDashboardTagsMain
        case .users: FrontendStrings.uiPanelConfigUsersCaption
        case .energy: FrontendStrings.uiPanelConfigEnergyCaption
        case .dhcp: FrontendStrings.uiPanelConfigNetworkDiscoveryDhcp
        case .ssdp: FrontendStrings.uiPanelConfigNetworkDiscoverySsdp
        case .zeroconf: FrontendStrings.uiPanelConfigNetworkDiscoveryZeroconf
        case let .system(page): Self.title(of: page)
        }
    }

    private static func title(of page: SystemSettingsPage) -> String {
        switch page {
        case .general: FrontendStrings.uiPanelConfigCoreCaption
        case .updates: FrontendStrings.uiPanelConfigUpdatesCaption
        case .repairs: FrontendStrings.uiPanelConfigRepairsCaption
        case .logs: FrontendStrings.uiPanelConfigLogsCaption
        case .backup: FrontendStrings.uiPanelConfigBackupCaption
        case .entityIdFormat: FrontendStrings.uiPanelConfigEntityIdFormatCaption
        case .analytics: FrontendStrings.uiPanelConfigAnalyticsCaption
        case .ai: FrontendStrings.uiPanelConfigAiCaption
        case .labs: FrontendStrings.uiPanelConfigLabsCaption
        case .network: FrontendStrings.uiPanelConfigNetworkCaption
        case .storage: FrontendStrings.uiPanelConfigStorageCaption
        case .hardware: FrontendStrings.uiPanelConfigHardwareCaption
        }
    }

    /// The icon the frontend gives the page.
    var icon: MaterialDesignIcons {
        switch self {
        case .devices: .devicesIcon
        case .entities: .shapeIcon
        case .helpers: .toolsIcon
        case .scenes: .paletteIcon
        case .scripts: .scriptTextIcon
        case .blueprints: .paletteSwatchIcon
        case .labels: .labelIcon
        case .zones: .mapMarkerRadiusIcon
        case .tags: .nfcVariantIcon
        case .users: .badgeAccountHorizontalIcon
        case .energy: .lightningBoltIcon
        case .dhcp, .ssdp, .zeroconf: .networkIcon
        case let .system(page): page.icon
        }
    }

    /// The integration that has to be loaded for the page to be there, if any.
    private var component: String? {
        switch self {
        case .scenes: "scene"
        case .scripts: "script"
        case .zones: "zone"
        case .tags: "tag"
        case .energy: "energy"
        case .dhcp: "dhcp"
        case .ssdp: "ssdp"
        case .zeroconf: "zeroconf"
        case .devices, .entities, .helpers, .blueprints, .labels, .users, .system: nil
        }
    }

    private func isListed(components: Set<String>) -> Bool {
        if case let .system(page) = self {
            return page.isListed(components: components)
        }
        return component.map(components.contains) ?? true
    }

    /// The pages a server has for its user: all of them are an administrator's.
    static func listed(hass: HomeAssistantSnapshot?) -> [NativeSettingsSubpage] {
        guard let hass, hass.user?.isAdmin == true else {
            return []
        }
        return allCases.filter { $0.isListed(components: hass.components) }
    }

    /// The pages of `listed` a search finds by their name.
    static func found(_ searchQuery: String, in listed: [NativeSettingsSubpage]) -> [NativeSettingsSubpage] {
        let query = searchQuery.trimmingCharacters(in: .whitespaces)
        return query.isEmpty ? [] : listed.filter { $0.title.localizedStandardContains(query) }
    }
}
