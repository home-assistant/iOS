import Foundation
import HADashboardKit
import HADashboardStrategies

/// Reads a fixture home from a JSON file holding the server's replies, with the readers the package
/// offers for each of them.
enum FixtureHomeLoader {
    /// - Parameter name: A JSON file in the app's bundle, without its extension.
    static func snapshot(fromResource name: String, user: DashboardUser) -> HomeAssistantSnapshot {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let object = try? JSONSerialization.jsonObject(with: data) else {
            return HomeAssistantSnapshot(user: user)
        }
        return snapshot(from: HADashboardValue(any: object), user: user)
    }

    /// - Parameter value: An object with the replies to `get_states` (`states`), the floor, area and
    ///   device registries, `config/entity_registry/list_for_display`, `energy/get_prefs`, and the
    ///   server's panels and components.
    static func snapshot(from value: HADashboardValue, user: DashboardUser) -> HomeAssistantSnapshot {
        let states = (value["states"]?.arrayValue ?? []).compactMap { state -> DashboardEntityState? in
            guard let entityId = state["entity_id"]?.stringValue else {
                return nil
            }
            return DashboardEntityState(
                entityId: entityId,
                state: state["state"]?.stringValue ?? "unknown",
                attributes: state["attributes"]?.objectValue ?? [:]
            )
        }
        return HomeAssistantSnapshot(
            states: states,
            entityOrder: states.map(\.entityId),
            entities: DashboardEntityRegistryEntry.list(fromDisplayList: value["entity_registry_display"] ?? .null),
            devices: DashboardDevice.list(from: value["device_registry"] ?? .null),
            areas: DashboardArea.list(from: value["area_registry"] ?? .null),
            floors: DashboardFloor.list(from: value["floor_registry"] ?? .null),
            panels: Set(value["panels"]?.stringArrayValue ?? []),
            components: Set(value["components"]?.stringArrayValue ?? []),
            user: user,
            energyPreferences: value["energy_prefs"].map(DashboardEnergyPreferences.init(value:)),
            predictedCommonControls: value["predicted_common_controls"]?.stringArrayValue
        )
    }
}
