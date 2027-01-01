import Foundation
import HADashboardUIKit
import HAKit

extension DashboardEnergyConfigModel {
    /// What the frontend's "Download diagnostics" writes (`_downloadDiagnostics`): the server's
    /// version, the configuration and what is wrong with it, and what is known of each statistic
    /// it names.
    func diagnostics() async -> HADashboardValue {
        let ids = (document?.configuredStatisticIds ?? []).sorted()
        let metadata = try? await host.dashboards(.statisticsMetadata(ids: ids)).get()
        let hass = host.context.hass
        // The states as they are: the snapshot keeps only some of their attributes.
        let states = host.context.states
        var byId: [String: HADashboardValue] = [:]
        for item in metadata?.arrayValue ?? [] {
            if let id = item["statistic_id"]?.stringValue, ids.contains(id) {
                byId[id] = item
            }
        }
        return [
            "version": serverVersion.map(HADashboardValue.string) ?? .null,
            "info": info ?? .null,
            "preferences": document?.value ?? .null,
            "metadata": .object(byId),
            "entities": .object(byId.keys.reduce(into: [:]) { $0[$1] = hass.entities[$1].map(Self.value(of:)) }),
            "states": .object(byId.keys.reduce(into: [:]) { $0[$1] = states.entity($1).map(Self.value(of:)) }),
            "issues": validationAnswer ?? .null,
        ]
    }

    /// The diagnostics as `energy_diagnostics.json` in the temporary folder. `nil` when it could
    /// not be written.
    func diagnosticsFile() async -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("energy_diagnostics.json")
        let content = await diagnostics().anyValue
        guard let data = try? JSONSerialization.data(
            withJSONObject: content,
            options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        ), (try? data.write(to: url)) != nil else {
            return nil
        }
        return url
    }

    private static func value(of state: HAEntity) -> HADashboardValue {
        [
            "entity_id": .string(state.entityId),
            "state": .string(state.state),
            "attributes": HADashboardValue(any: state.attributes.dictionary),
            "last_changed": .string(state.lastChanged.ISO8601Format()),
            "last_updated": .string(state.lastUpdated.ISO8601Format()),
        ]
    }

    private static func value(of entry: DashboardEntityRegistryEntry) -> HADashboardValue {
        var value: [String: HADashboardValue] = [
            "entity_id": .string(entry.entityId),
            "labels": .array(entry.labels.map(HADashboardValue.string)),
            "has_entity_name": .bool(entry.hasEntityName),
        ]
        value["device_id"] = entry.deviceId.map(HADashboardValue.string)
        value["area_id"] = entry.areaId.map(HADashboardValue.string)
        value["platform"] = entry.platform.map(HADashboardValue.string)
        value["entity_category"] = entry.entityCategory.map(HADashboardValue.string)
        value["name"] = entry.name.map(HADashboardValue.string)
        value["translation_key"] = entry.translationKey.map(HADashboardValue.string)
        if entry.isHidden {
            value["hidden"] = true
        }
        return .object(value)
    }
}
