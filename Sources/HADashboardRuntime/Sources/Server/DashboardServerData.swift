import Foundation
import HAKit

/// What the home dashboard is generated from, as the server last answered: the registries, what
/// the server runs, who is asking and what they set up in the frontend.
///
/// It is read from the server's answers kept by name, which is also the form they are saved in
/// for the next launch.
public struct DashboardServerData {
    /// The names the server's answers are kept under.
    public enum Key {
        public static let config = "config"
        public static let user = "user"
        public static let areas = "areas"
        public static let floors = "floors"
        public static let devices = "devices"
        public static let entities = "entities"
        public static let panels = "panels"
        public static let platformIcons = "platform_icons"
        public static let energy = "energy"
        public static let prediction = "prediction"
        public static let systemData = "system_data"
        public static let entityOrder = "entity_order"
        public static let locale = "locale"
        public static let translations = "translations"
        /// `frontend/get_themes`: the server's themes and its default ones.
        public static let themes = "themes"
        /// The theme the user chose in their profile, under the `theme` key of their data.
        public static let themeSettings = "theme_settings"
    }

    public init() {}

    public private(set) var areas: [DashboardArea] = []
    public private(set) var floors: [DashboardFloor] = []
    public private(set) var devices: [DashboardDevice] = []
    public private(set) var entityRegistry: [DashboardEntityRegistryEntry] = []
    /// The ids of the server's entities in the order it holds their states.
    public private(set) var entityOrder: [String] = []
    public private(set) var panels: Set<String> = []
    public private(set) var components: Set<String> = []
    public private(set) var user: DashboardUser?
    public private(set) var isRunning = true
    public private(set) var isRecoveryMode = false
    /// The server's units by what they measure, and its time zone.
    public private(set) var unitSystem: [String: String] = [:]
    public private(set) var timeZone: String?
    /// The currency costs are counted in, as the server's configuration names it: `EUR`.
    public private(set) var currency: String?
    /// What the frontend saved of the user's language and formats.
    public private(set) var locale: HADashboardValue?
    /// What the server's integrations call their entities' states, by translation key.
    public private(set) var translations: [String: String] = [:]
    public private(set) var energyPreferences: DashboardEnergyPreferences?
    /// What the energy dashboard is set up to read, in full.
    public private(set) var energy = EnergyDashboardPreferences()
    public private(set) var predictedCommonControls: [String]?
    /// The server's themes; none, the frontend's own, until it says.
    public private(set) var themes = DashboardThemes()
    /// The theme the user chose; `nil` when they never chose.
    public private(set) var themeSettings: ThemeSettings?
    /// The frontend's system data, by key: the user's favorites, hidden entities and shortcuts.
    public private(set) var systemData: [String: HADashboardValue] = [:]
    /// The icons integrations give their own entities, as `frontend/get_icons` answers.
    public private(set) var platformIcons: HADashboardValue?
    /// The name the server gives each of the user's dashboards, by the first component of its
    /// address.
    public private(set) var dashboardTitles: [String: String] = [:]
    /// How each of the user's dashboards is kept on the server: "storage" or "yaml".
    public private(set) var dashboardModes: [String: String] = [:]
    /// The panels that are a web page and stay one (a site the user put in the sidebar, the
    /// interface of an add-on), by the first component of their address.
    public private(set) var webPanels: [String: DashboardWebPanel] = [:]

    /// Takes what the server says about itself and about who is asking.
    public mutating func applyServer(_ responses: [String: HADashboardValue]) {
        if let config = responses[Key.config] {
            currency = config["currency"]?.stringValue
            components = Set(config["components"]?.stringArrayValue ?? [])
            isRunning = config["state"]?.stringValue.map { $0 == "RUNNING" } ?? true
            isRecoveryMode = config["recovery_mode"]?.boolValue ?? false
            unitSystem = config["unit_system"]?.objectValue?.compactMapValues(\.stringValue) ?? unitSystem
            timeZone = config["time_zone"]?.stringValue ?? timeZone
        }
        if let currentUser = responses[Key.user], let id = currentUser["id"]?.stringValue {
            user = DashboardUser(
                id: id,
                name: currentUser["name"]?.stringValue,
                isAdmin: currentUser["is_admin"]?.boolValue ?? false
            )
        }
    }

    /// Takes the registries and settings the home dashboard is generated from.
    public mutating func applyRegistries(_ responses: [String: HADashboardValue]) {
        areas = responses[Key.areas].map(DashboardArea.list(from:)) ?? []
        entityRegistry = responses[Key.entities].map(DashboardEntityRegistryEntry.list(fromDisplayList:)) ?? []
        floors = responses[Key.floors].map(DashboardFloor.list(from:)) ?? []
        devices = responses[Key.devices].map(DashboardDevice.list(from:)) ?? []
        let panelsByPath = responses[Key.panels]?.objectValue ?? [:]
        panels = Set(panelsByPath.keys)
        let lovelacePanels = panelsByPath.filter { $0.value["component_name"]?.stringValue == "lovelace" }
        dashboardTitles = lovelacePanels.compactMapValues { $0["title"]?.stringValue }
        dashboardModes = lovelacePanels.mapValues { $0["config"]?["mode"]?.stringValue ?? "storage" }
        webPanels = panelsByPath.compactMapValues(DashboardWebPanel.init(panel:))
        energyPreferences = responses[Key.energy].map(DashboardEnergyPreferences.init(value:))
        energy = responses[Key.energy].map(EnergyDashboardPreferences.init(value:)) ?? EnergyDashboardPreferences()
        predictedCommonControls = responses[Key.prediction]?["entities"]?.stringArrayValue
        systemData = responses[Key.systemData]?.objectValue ?? [:]
        platformIcons = responses[Key.platformIcons] ?? platformIcons
        entityOrder = responses[Key.entityOrder]?.stringArrayValue ?? entityOrder
        locale = responses[Key.locale] ?? locale
        translations = responses[Key.translations]?.objectValue?.compactMapValues(\.stringValue) ?? translations
        themes = responses[Key.themes].map(DashboardThemes.init(value:)) ?? themes
        themeSettings = responses[Key.themeSettings].map(ThemeSettings.init(value:)) ?? themeSettings
    }

    /// How this server and its user want things written.
    ///
    /// - Parameter fallbackLanguage: the language to write in when the user's profile names none.
    public func wording(fallbackLanguage: String) -> DashboardWording {
        DashboardWording(
            userData: locale,
            fallbackLanguage: fallbackLanguage,
            translations: translations,
            timeZone: timeZone,
            unitSystem: unitSystem
        )
    }

    /// What the frontend saved for the user under a key.
    public func systemData(_ key: FrontendSystemDataKey) -> HADashboardValue? {
        systemData[key.rawValue]
    }

    /// Takes what the frontend saved under a key, when it changed.
    ///
    /// - Returns: whether it was a change.
    public mutating func setSystemData(_ value: HADashboardValue?, for key: FrontendSystemDataKey) -> Bool {
        guard systemData[key.rawValue] != value else {
            return false
        }
        systemData[key.rawValue] = value
        return true
    }

    /// The `strategy:` mapping the frontend's home panel builds from the user's saved settings.
    public var strategyOptions: HADashboardValue {
        let home = systemData(.home)
        return [
            "type": "home",
            "home_panel": true,
            "favorite_entities": home?["favorite_entities"] ?? .null,
            "hide_welcome_message": home?["hide_welcome_message"] ?? .null,
            "hide_suggested_entities": home?["hide_suggested_entities"] ?? .null,
            "shortcuts": home?["shortcuts"] ?? .null,
            "alert_entities": systemData(.security)?["alert_entities"] ?? .null,
            "security_hidden_entities": systemData(.security)?["hidden"] ?? .null,
            "maintenance_hidden_entities": systemData(.maintenance)?["hidden"] ?? .null,
            "climate_hidden_entities": systemData(.climate)?["hidden"] ?? .null,
            "light_hidden_entities": systemData(.light)?["hidden"] ?? .null,
        ]
    }

    /// The frontend's `hass`, reduced to what strategies read, with the states as they are now.
    public func snapshot(states: Set<HAEntity>) -> HomeAssistantSnapshot {
        HomeAssistantSnapshot(
            states: states.map { entity in
                let attributes = entity.attributes.dictionary
                var kept: [String: HADashboardValue] = [:]
                for attribute in StrategyStateAttribute.allCases {
                    if let value = attributes[attribute.rawValue] {
                        kept[attribute.rawValue] = HADashboardValue(any: value)
                    }
                }
                return DashboardEntityState(entityId: entity.entityId, state: entity.state, attributes: kept)
            },
            entityOrder: entityOrder,
            entities: entityRegistry,
            devices: devices,
            areas: areas,
            floors: floors,
            panels: panels,
            components: components,
            user: user,
            isRunning: isRunning,
            isRecoveryMode: isRecoveryMode,
            energyPreferences: energyPreferences,
            predictedCommonControls: predictedCommonControls
        )
    }
}
