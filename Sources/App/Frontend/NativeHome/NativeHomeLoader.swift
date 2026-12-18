import AppIntents
import Foundation
import Shared

/// Asks a server for what the native dashboards are drawn from, and hands the answers back by
/// name, the way they are kept and saved.
///
/// Each question is an App Intent of its own. This only says which to ask, in what order, and
/// reads their JSON replies.
@MainActor
struct NativeHomeLoader {
    /// The identifier of the server to ask.
    let serverId: String

    private typealias Key = DashboardServerData.Key

    /// What the server says about itself and about who is asking, over the answers there were.
    /// Which other questions are worth asking depends on it.
    func serverResponses(over responses: [String: HADashboardValue]) async -> [String: HADashboardValue] {
        async let configValue = value { try await GetServerConfigurationAppIntent(serverId: serverId).perform().value }
        async let userValue = value { try await GetCurrentUserAppIntent(serverId: serverId).perform().value }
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
    /// - Parameter components: what the server runs, so that it is not asked for what it has not.
    /// - Returns: `nil` when the server did not give its areas and entities, without which there
    ///   is no home to draw.
    func registryResponses(
        over responses: [String: HADashboardValue],
        components: Set<String>,
        fallbackLanguage: String
    ) async -> [String: HADashboardValue]? {
        async let areasValue = value { try await GetAreaRegistryAppIntent(serverId: serverId).perform().value }
        async let floorsValue = value { try await GetFloorRegistryAppIntent(serverId: serverId).perform().value }
        async let devicesValue = value { try await GetDeviceRegistryAppIntent(serverId: serverId).perform().value }
        async let entitiesValue = value { try await GetEntityRegistryAppIntent(serverId: serverId).perform().value }
        async let panelsValue = value { try await GetPanelsAppIntent(serverId: serverId).perform().value }
        async let platformIconsValue = value { try await GetEntityIconsAppIntent(serverId: serverId).perform().value }
        // Asking for these on a server that does not run the integration is an error in its log.
        let hasEnergy = components.contains(ServerComponent.energy.rawValue)
        let hasUsagePrediction = components.contains(ServerComponent.usagePrediction.rawValue)
        async let energyValue = hasEnergy
            ? value { try await GetEnergyPreferencesAppIntent(serverId: serverId).perform().value }
            : nil
        async let predictionValue = hasUsagePrediction
            ? value { try await GetCommonControlsAppIntent(serverId: serverId).perform().value }
            : nil
        async let savedSettings = systemData()
        async let orderValue = value { try await GetEntityOrderAppIntent(serverId: serverId).perform().value }
        async let wording = wording(fallbackLanguage: fallbackLanguage)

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
        let (locale, translations) = await wording
        fresh[Key.locale] = locale ?? fresh[Key.locale]
        fresh[Key.translations] = translations ?? fresh[Key.translations]
        return fresh
    }

    /// How the user wants things written, and what the server's integrations call their
    /// entities' states in the user's language.
    ///
    /// - Parameter fallbackLanguage: the language to read the names in when the user chose none
    ///   in their profile, which is where the frontend falls back to the browser's.
    /// - Returns: the user's formats as the frontend saved them, and the names by their key,
    ///   each `nil` when the server did not answer.
    private func wording(fallbackLanguage: String) async
        -> (locale: HADashboardValue?, translations: HADashboardValue?) {
        let saved = await value {
            try await GetFrontendUserDataAppIntent(serverId: serverId, key: FrontendUserDataKey.language.rawValue)
                .perform().value
        }
        let locale = saved?["value"]
        let language = locale?["language"]?.stringValue ?? fallbackLanguage
        var resources: [String: HADashboardValue] = [:]
        var answered = false
        await withTaskGroup(of: HADashboardValue?.self) { group in
            for category in FrontendTranslationCategory.allCases {
                group.addTask {
                    await value {
                        try await GetFrontendTranslationsAppIntent(
                            serverId: serverId,
                            language: language,
                            category: category.rawValue
                        ).perform().value
                    }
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
                    let reply = await value {
                        try await GetFrontendSystemDataAppIntent(serverId: serverId, key: key.rawValue).perform().value
                    }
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
    func dashboardConfiguration(urlPath: String) async -> HADashboardValue? {
        // The dashboard at `/lovelace` is the one with no address of its own.
        let ownPath = urlPath == Self.defaultDashboardPath ? nil : urlPath
        return await value {
            try await GetDashboardConfigurationAppIntent(serverId: serverId, urlPath: ownPath).perform().value
        }
    }

    /// The address of the dashboard that has none of its own.
    private static let defaultDashboardPath = "lovelace"

    /// How many repairs the server has that were not set aside. `nil` when it did not say.
    func activeRepairsCount() async -> Int? {
        let reply = await value { try await GetRepairsAppIntent(serverId: serverId).perform().value }
        guard let issues = reply?["issues"]?.arrayValue else {
            return nil
        }
        return issues.filter { $0["ignored"]?.boolValue != true }.count
    }

    /// Runs one of the reading intents and reads its JSON reply.
    ///
    /// - Returns: `nil` when the server refused the question (it does not know it, or the user
    ///   may not ask it), could not be reached, or the task was cancelled.
    private func value(_ reply: () async throws -> String?) async -> HADashboardValue? {
        do {
            return try await HADashboardValue(jsonText: reply())
        } catch {
            Current.Log.info("Native home: a question to the server failed: \(error)")
            return nil
        }
    }
}
