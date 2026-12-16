import Foundation
import Shared

/// Asks a server for what the native dashboards are drawn from, and hands the answers back by
/// name, the way they are kept and saved.
@MainActor
struct NativeHomeLoader {
    let connection: NativeHomeConnection

    /// The keys of the frontend's system data the home dashboard is configured by.
    static let systemDataKeys = ["home", "security", "maintenance", "climate", "light"]

    private typealias Key = NativeHomeServerData.Key

    /// What the server says about itself and about who is asking, over the answers there were.
    /// Which other commands are worth sending depends on it.
    func serverResponses(over responses: [String: HADashboardValue]) async -> [String: HADashboardValue] {
        async let configValue = connection.value("get_config")
        async let userValue = connection.value("auth/current_user")
        var fresh = responses
        // Only what is read of them is kept: the rest (where the home is, who else has an
        // account) has no place in a file on the device.
        if let config = await configValue {
            fresh[Key.config] = [
                "components": config["components"] ?? .null,
                "state": config["state"] ?? .null,
                "recovery_mode": config["recovery_mode"] ?? .null,
                "unit_system": ["temperature": config["unit_system"]?["temperature"] ?? .null],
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
        components: Set<String>
    ) async -> [String: HADashboardValue]? {
        async let areasValue = connection.value("config/area_registry/list")
        async let floorsValue = connection.value("config/floor_registry/list")
        async let devicesValue = connection.value("config/device_registry/list")
        async let entitiesValue = connection.value("config/entity_registry/list_for_display")
        async let panelsValue = connection.value("get_panels")
        async let platformIconsValue = connection.value("frontend/get_icons", data: ["category": "entity"])
        // Asking for these on a server that does not run the integration is an error in its log.
        let hasEnergy = components.contains("energy")
        let hasUsagePrediction = components.contains("usage_prediction")
        async let energyValue = hasEnergy ? connection.value("energy/get_prefs") : nil
        async let predictionValue = hasUsagePrediction ? connection.value("usage_prediction/common_control") : nil
        async let savedSettings = systemData()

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
        return fresh
    }

    /// Reads the settings the user saved for the home dashboard in the frontend.
    private func systemData() async -> [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [:]
        await withTaskGroup(of: (String, HADashboardValue?).self) { group in
            for key in Self.systemDataKeys {
                group.addTask {
                    await (key, connection.value("frontend/get_system_data", data: ["key": key])?["value"])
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
        await connection.value(
            "lovelace/config",
            data: ["url_path": urlPath == "lovelace" ? NSNull() : urlPath, "force": false]
        )
    }

    /// How many repairs the server has that were not set aside. `nil` when it did not say.
    func activeRepairsCount() async -> Int? {
        guard let issues = await connection.value("repairs/list_issues")?["issues"]?.arrayValue else {
            return nil
        }
        return issues.filter { $0["ignored"]?.boolValue != true }.count
    }
}
