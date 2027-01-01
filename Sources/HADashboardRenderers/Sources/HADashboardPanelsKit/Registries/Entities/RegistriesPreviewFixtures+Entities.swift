import HADashboardUIKit
import SwiftUI

extension RegistriesPreviewFixtures {
    /// What the server answers a request about the entities, `nil` for any other.
    static func entitiesAnswer(_ request: RegistriesServerRequest) -> HADashboardValue? {
        switch request {
        case let .entity(entityId):
            return entityEntries[entityId]
        case let .updateEntity(entityId, changes):
            guard let entry = entityEntries[entityId] else {
                return nil
            }
            var answer: [String: HADashboardValue] = ["entity_entry": entry.merging(changes)]
            if changes["disabled_by"] == .null, entry["disabled_by"]?.isNull == false {
                // An entity that was enabled shows once its integration was loaded again.
                answer["reload_delay"] = 30
            }
            return .object(answer)
        case let .automaticEntityIds(entityIds):
            var answer: [String: HADashboardValue] = [:]
            for entityId in entityIds {
                answer[entityId] = entityEntries[entityId] == nil ? .null : .string(automaticEntityId(entityId))
            }
            return .object(answer)
        default:
            return nil
        }
    }

    /// The id the fixture server would give an entity today: its area before its own name, as
    /// the server writes the ids of entities in an area.
    private static func automaticEntityId(_ entityId: String) -> String {
        guard let entry = entityEntries[entityId].flatMap(RegistriesEntityEntry.init(value:)),
              let areaId = entry.areaId, !entry.objectId.hasPrefix(areaId) else {
            return entityId
        }
        return "\(entry.domain).\(areaId)_\(entry.objectId)"
    }

    /// An entry as `config/entity_registry/get` writes it.
    private static func entityEntry(
        _ entityId: String,
        platform: String,
        device: String? = nil,
        area: String? = nil,
        originalName: String? = nil,
        originalDeviceClass: String? = nil,
        entry: String? = nil,
        category: String? = nil,
        disabledBy: String? = nil,
        labels: [String] = [],
        aliases: [HADashboardValue] = [.null],
        options: [String: HADashboardValue] = [:],
        capabilities: HADashboardValue = .null
    ) -> HADashboardValue {
        let text: (String?) -> HADashboardValue = { $0.map(HADashboardValue.string) ?? .null }
        return [
            "id": .string("\(entityId)-id"),
            "entity_id": .string(entityId),
            "unique_id": .string("\(entityId)-unique"),
            "platform": .string(platform),
            "name": .null,
            "original_name": text(originalName),
            "icon": .null,
            "original_icon": .null,
            "device_id": text(device),
            "area_id": text(area),
            "config_entry_id": text(entry),
            "config_subentry_id": .null,
            "next_name_part": .string(device == nil ? "area" : "device"),
            "labels": .array(labels.map(HADashboardValue.string)),
            "aliases": .array(aliases),
            "disabled_by": text(disabledBy),
            "hidden_by": .null,
            "entity_category": text(category),
            "translation_key": .null,
            "device_class": .null,
            "original_device_class": text(originalDeviceClass),
            "options": .object(options),
            "capabilities": capabilities,
            "categories": [:],
            "created_at": 1_797_792_736.32,
            "modified_at": 1_797_793_089.68,
        ]
    }

    /// The entities of the preview home the settings are drawn for, by entity id: a main entity
    /// of a device, a lock with a default code and a label, a sensor with a unit and a
    /// precision, a cover with a type, and a sensor its integration disabled.
    static let entityEntries: [String: HADashboardValue] = [
        "light.ceiling": entityEntry(
            "light.ceiling",
            platform: "hue",
            device: "ceiling_light",
            entry: "hue",
            aliases: [.null, "Big light", "Chandelier"],
            options: ["conversation": ["should_expose": true], "cloud.alexa": ["should_expose": true]],
            capabilities: ["supported_color_modes": ["color_temp", "hs"]]
        ),
        "lock.front_door": entityEntry(
            "lock.front_door",
            platform: "demo",
            area: "hallway",
            originalName: "Front door",
            labels: ["security"],
            options: ["conversation": ["should_expose": false], "lock": ["default_code": "1234"]]
        ),
        "sensor.living_room_temperature": entityEntry(
            "sensor.living_room_temperature",
            platform: "demo",
            area: "living_room",
            originalName: "Living room temperature",
            originalDeviceClass: "temperature",
            options: ["conversation": ["should_expose": true], "sensor": ["suggested_display_precision": 1]],
            capabilities: ["state_class": "measurement"]
        ),
        "cover.blinds": entityEntry(
            "cover.blinds",
            platform: "demo",
            area: "living_room",
            originalName: "Blinds",
            originalDeviceClass: "blind",
            aliases: [.null, "Shades"],
            options: ["conversation": ["should_expose": true]]
        ),
        "sensor.ceiling_light_power": entityEntry(
            "sensor.ceiling_light_power",
            platform: "hue",
            device: "ceiling_light",
            originalName: "Power",
            originalDeviceClass: "power",
            entry: "hue",
            category: "diagnostic",
            disabledBy: "integration"
        ),
    ]

    /// What the settings form reads for one of ``entityEntries`` on the preview home, with the
    /// units the fixture server converts a temperature to.
    ///
    /// - Parameter isRestored: Whether the entity's integration is gone and only its last state
    ///   is left, which is when it can be deleted.
    static func entityInput(_ entityId: String, isRestored: Bool = false) -> RegistriesEntityEditorInput {
        let hass = DashboardConfigPreviewFixtures.hass
        let entry = entityEntries[entityId].flatMap(RegistriesEntityEntry.init(value:))
            ?? RegistriesEntityEntry(entityId: entityId)
        let state = hass.states[entityId]
        let device = ConfigDevice.list(from: DashboardConfigPreviewFixtures.devices).first { $0.id == entry.deviceId }
        var attributes = state?.attributes ?? [:]
        if isRestored {
            attributes["restored"] = true
        }
        return RegistriesEntityEditorInput(
            entry: entry,
            state: state?.state,
            attributes: attributes,
            deviceName: device.map { $0.displayName ?? "" },
            isDeviceDisabled: device?.disabledBy != nil,
            deviceAreaName: hass.area(device?.areaId)?.name,
            convertibleUnits: entry.originalDeviceClass == "temperature" ? ["K", "°C", "°F"] : []
        )
    }
}
