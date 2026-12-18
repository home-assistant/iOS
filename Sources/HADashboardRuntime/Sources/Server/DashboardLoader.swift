import Foundation

/// Asks a server for what the dashboards are drawn from, and hands the answers back by name
/// (``DashboardServerData/Key``), the way they are kept and saved.
///
/// It only says which questions to ask, in what order, and what of the answers to keep. Putting
/// them to the server is ``DashboardServerAsking``'s.
public struct DashboardLoader: Sendable {
    private let server: any DashboardServerAsking

    private typealias Key = DashboardServerData.Key

    public init(server: any DashboardServerAsking) {
        self.server = server
    }

    /// What the server says about itself and about who is asking, over the answers there were.
    /// Which other questions are worth asking depends on it.
    public func serverResponses(over responses: [String: HADashboardValue]) async -> [String: HADashboardValue] {
        async let configValue = server.answer(to: .config)
        async let userValue = server.answer(to: .currentUser)
        var fresh = responses
        // Only what is read of them is kept: the rest (where the home is, who else has an
        // account) has no place in a file on the device.
        if let config = await configValue {
            fresh[Key.config] = [
                "components": config["components"] ?? .null,
                "state": config["state"] ?? .null,
                "recovery_mode": config["recovery_mode"] ?? .null,
                "unit_system": config["unit_system"] ?? .null,
                "time_zone": config["time_zone"] ?? .null,
                "currency": config["currency"] ?? .null,
            ]
        }
        if let currentUser = await userValue {
            fresh[Key.user] = [
                "id": currentUser["id"] ?? .null,
                "name": currentUser["name"] ?? .null,
                "is_admin": currentUser["is_admin"] ?? .null,
            ]
        }
        return fresh
    }

    /// The registries and settings the home dashboard is generated from, over the answers there
    /// were.
    ///
    /// - Parameters:
    ///   - components: what the server runs, so that it is not asked for what it has not.
    ///   - fallbackLanguage: the language to read the names in when the user chose none in their
    ///     profile, which is where the frontend falls back to the browser's.
    /// - Returns: `nil` when the server did not give its areas and entities, without which there
    ///   is no home to draw.
    public func registryResponses(
        over responses: [String: HADashboardValue],
        components: Set<String>,
        fallbackLanguage: String
    ) async -> [String: HADashboardValue]? {
        async let areasValue = server.answer(to: .areas)
        async let floorsValue = server.answer(to: .floors)
        async let devicesValue = server.answer(to: .devices)
        async let entitiesValue = server.answer(to: .entities)
        async let panelsValue = server.answer(to: .panels)
        async let platformIconsValue = server.answer(to: .entityIcons)
        // Asking for these on a server that does not run the integration is an error in its log.
        let hasEnergy = components.contains(ServerComponent.energy.rawValue)
        let hasUsagePrediction = components.contains(ServerComponent.usagePrediction.rawValue)
        async let energyValue = hasEnergy ? server.answer(to: .energyPreferences) : nil
        async let predictionValue = hasUsagePrediction ? server.answer(to: .commonControls) : nil
        async let savedSettings = systemData()
        async let orderValue = server.answer(to: .entityOrder)
        async let wording = wording(fallbackLanguage: fallbackLanguage)
        async let themesValue = server.answer(to: .themes)
        async let themeValue = server.answer(to: .frontendUserData(.theme))

        guard let areasValue = await areasValue, let entitiesValue = await entitiesValue else {
            return nil
        }
        var fresh = responses
        fresh[Key.areas] = areasValue
        fresh[Key.entities] = entitiesValue
        fresh[Key.floors] = await floorsValue
        fresh[Key.devices] = await devicesValue
        fresh[Key.panels] = await panelsValue
        // An answer that did not come leaves the icons there were.
        if let icons = await platformIconsValue?["resources"] {
            fresh[Key.platformIcons] = icons
        }
        fresh[Key.energy] = await energyValue
        fresh[Key.prediction] = await predictionValue
        fresh[Key.systemData] = await .object(savedSettings)
        // An answer that did not come leaves the order there was.
        if let order = await orderValue {
            fresh[Key.entityOrder] = order
        }
        // An answer that did not come leaves the themes there were.
        if let themes = await themesValue {
            fresh[Key.themes] = themes
        }
        if let theme = await themeValue {
            fresh[Key.themeSettings] = theme["value"] ?? .null
        }
        let (locale, translations) = await wording
        fresh[Key.locale] = locale ?? fresh[Key.locale]
        fresh[Key.translations] = translations ?? fresh[Key.translations]
        return fresh
    }

    /// How the user wants things written, and what the server's integrations call their
    /// entities' states in the user's language.
    ///
    /// - Returns: the user's formats as the frontend saved them, and the names by their key,
    ///   each `nil` when the server did not answer.
    private func wording(fallbackLanguage: String) async
        -> (locale: HADashboardValue?, translations: HADashboardValue?) {
        let saved = await server.answer(to: .frontendUserData(.language))
        let locale = saved?["value"]
        let language = locale?["language"]?.stringValue ?? fallbackLanguage
        var resources: [String: HADashboardValue] = [:]
        var answered = false
        await withTaskGroup(of: HADashboardValue?.self) { group in
            for category in FrontendTranslationCategory.dashboardWording {
                group.addTask {
                    await server.answer(to: .translations(language: language, category: category))
                }
            }
            for await reply in group {
                if let found = reply?["resources"]?.objectValue {
                    answered = true
                    resources.merge(found) { current, _ in current }
                }
            }
        }
        // No profile data is an answer too: the user never changed a format.
        return (saved == nil ? nil : locale ?? [:], answered ? .object(resources) : nil)
    }

    /// Reads the settings the user saved for the built-in dashboards in the frontend, by key.
    private func systemData() async -> [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [:]
        await withTaskGroup(of: (String, HADashboardValue?).self) { group in
            for key in FrontendSystemDataKey.allCases {
                group.addTask {
                    let reply = await server.answer(to: .frontendSystemData(key))
                    return (key.rawValue, reply?["value"])
                }
            }
            for await (key, value) in group {
                data[key] = value
            }
        }
        return data
    }

    /// The configuration of one of the user's dashboards. `nil` when the server has none for it,
    /// which is a dashboard the frontend generates on its own, or did not answer.
    public func dashboardConfiguration(urlPath: String) async -> HADashboardValue? {
        // The dashboard at `/lovelace` is the one with no address of its own.
        await server.answer(to: .dashboardConfiguration(urlPath: urlPath == Self.defaultDashboardPath ? nil : urlPath))
    }

    /// The address of the dashboard that has none of its own.
    private static let defaultDashboardPath = "lovelace"

    /// How many repairs the server has that were not set aside. `nil` when it did not say.
    /// What some integrations are called and call their config flows, in a language, by their
    /// key: what the devices they discovered are named with. The titles of integrations that are
    /// not set up are not among the dashboards' words.
    public func configTranslations(language: String, integrations: [String]) async -> [String: String] {
        guard !integrations.isEmpty else {
            return [:]
        }
        let integrations = integrations.sorted()
        async let config = server.answer(to: .integrationTranslations(
            language: language,
            category: .config,
            integrations: integrations
        ))
        async let titles = server.answer(to: .integrationTranslations(
            language: language,
            category: .title,
            integrations: integrations
        ))
        var translations: [String: String] = [:]
        for reply in await [config, titles] {
            for (key, value) in reply?["resources"]?.objectValue ?? [:] {
                translations[key] = value.stringValue
            }
        }
        return translations
    }

    /// The issues the integrations raised and what they call them, in a language. `nil` when the
    /// server could not be asked.
    public func repairs(language: String) async -> RepairsPage? {
        async let issues = server.answer(to: .repairs)
        async let words = server.answer(to: .translations(language: language, category: .issues))
        guard let issues = await issues else {
            return nil
        }
        var translations: [String: String] = [:]
        for (key, value) in await words?["resources"]?.objectValue ?? [:] {
            translations[key] = value.stringValue
        }
        return RepairsPage(issues: issues, translations: translations)
    }

    public func activeRepairsCount() async -> Int? {
        guard let issues = await server.answer(to: .repairs)?["issues"]?.arrayValue else {
            return nil
        }
        return issues.filter { $0["ignored"]?.boolValue != true }.count
    }
}
