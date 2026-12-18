import Foundation
import HADashboardUI
import HAKit

/// The preview home of `DashboardPreviewFixtures`, with the entities a few features need besides
/// (a vacuum, a mower, a counter, a number, a select, a thermostat with modes, a fan with presets,
/// a player that plays), in UTC, for the snapshot tests.
@MainActor
enum DashboardSnapshotFixtures {
    static let extraEntities: [HAEntity] = [
        // Start, pause, stop, return home, state.
        DashboardPreviewFixtures.entity("vacuum.robot", "docked", [
            "friendly_name": "Robot vacuum",
            "supported_features": 1 | 4 | 8 | 16 | 4096 | 8192,
        ]),
        // Start mowing, pause, dock.
        DashboardPreviewFixtures.entity("lawn_mower.garden", "docked", [
            "friendly_name": "Mower",
            "supported_features": 1 | 2 | 4,
        ]),
        DashboardPreviewFixtures.entity("counter.visitors", "3", [
            "friendly_name": "Visitors",
            "minimum": 0,
            "maximum": 10,
            "step": 1,
        ]),
        DashboardPreviewFixtures.entity("number.target_humidity", "45", [
            "friendly_name": "Target humidity",
            "min": 30,
            "max": 70,
            "step": 5,
            "mode": "box",
            "unit_of_measurement": "%",
        ]),
        DashboardPreviewFixtures.entity("select.heating_mode", "comfort", [
            "friendly_name": "Heating mode",
            "options": ["eco", "comfort", "boost"],
        ]),
        DashboardPreviewFixtures.entity("climate.bedroom", "heat", [
            "friendly_name": "Bedroom thermostat",
            "current_temperature": 19,
            "temperature": 20,
            "hvac_modes": ["off", "heat", "cool", "auto"],
            "preset_modes": ["home", "away", "sleep"],
            "preset_mode": "home",
            // Target temperature, preset mode.
            "supported_features": 1 | 16,
            "min_temp": 7,
            "max_temp": 30,
        ]),
        DashboardPreviewFixtures.entity("fan.bedroom", "on", [
            "friendly_name": "Bedroom fan",
            "percentage": 66,
            "percentage_step": 33.333333333333336,
            "preset_modes": ["auto", "sleep", "nature"],
            "preset_mode": "auto",
            // Set speed, preset mode.
            "supported_features": 1 | 8,
        ]),
        DashboardPreviewFixtures.entity("media_player.living_room", "playing", [
            "friendly_name": "Living room speaker",
            "media_title": "Night Drive",
            "media_artist": "The Midnight",
            "volume_level": 0.4,
            // Pause, volume, previous, next, play.
            "supported_features": 1 | 4 | 16 | 32 | 16384,
        ]),
        // Covers, valves and actions.
        // Every position and tilt feature, three quarters open with its slats a quarter turned.
        DashboardPreviewFixtures.entity("cover.office_blinds", "open", [
            "friendly_name": "Office blinds",
            "device_class": "blind",
            "current_position": 75,
            "current_tilt_position": 25,
            "supported_features": 255,
        ]),
        // Open, close, set position.
        DashboardPreviewFixtures.entity("valve.garden", "open", [
            "friendly_name": "Garden valve",
            "current_position": 75,
            "supported_features": 1 | 2 | 4,
        ]),
        // Open the door.
        DashboardPreviewFixtures.entity("lock.back_door", "locked", [
            "friendly_name": "Back door",
            "supported_features": 1,
        ]),
        DashboardPreviewFixtures.entity("button.doorbell", "unknown", ["friendly_name": "Doorbell"]),
        // Install, backup.
        DashboardPreviewFixtures.entity("update.core", "on", [
            "friendly_name": "Home Assistant Core",
            "title": "Home Assistant Core",
            "installed_version": "2026.12.1",
            "latest_version": "2026.12.2",
            "supported_features": 1 | 8,
        ]),
        DashboardPreviewFixtures.entity("date.trip", "2026-12-24", ["friendly_name": "Trip"]),
    ].compactMap { $0 }

    /// Every entity, changed two hours before the tests run: the details say how long ago an
    /// entity changed, which for a fixed date would read differently each month.
    static let entities: [HAEntity] = {
        let changed = Date().addingTimeInterval(-2 * 3600)
        return (DashboardPreviewFixtures.entities + extraEntities).compactMap { entity in
            try? HAEntity(
                entityId: entity.entityId,
                state: entity.state,
                lastChanged: changed,
                lastUpdated: changed,
                attributes: entity.attributes.dictionary,
                context: .init(id: entity.entityId, userId: nil, parentId: nil)
            )
        }
    }()

    static let hass: HomeAssistantSnapshot = {
        var hass = DashboardPreviewFixtures.hass
        for entity in extraEntities {
            hass.states[entity.entityId] = DashboardEntityState(
                entityId: entity.entityId,
                state: entity.state,
                attributes: HADashboardValue(any: entity.attributes.dictionary).objectValue ?? [:]
            )
        }
        hass.entities["climate.bedroom"] = DashboardEntityRegistryEntry(entityId: "climate.bedroom", areaId: "bedroom")
        hass.entities["fan.bedroom"] = DashboardEntityRegistryEntry(entityId: "fan.bedroom", areaId: "bedroom")
        // Hidden, so the updates card keeps counting the two it was drawn with.
        hass.entities["update.core"] = DashboardEntityRegistryEntry(entityId: "update.core", isHidden: true)
        return hass
    }()

    /// A context over the home, in UTC, with one repair and two updates waiting. Taps go nowhere.
    static let context: DashboardContext = {
        let context = DashboardContext(
            hass: hass,
            states: DashboardStateStore(entities: entities),
            describer: DashboardPreviewFixtures.describer,
            wording: DashboardWording(userData: ["language": "en", "time_zone": "server"], timeZone: "UTC")
        )
        context.connectRenderer()
        context.repairsCount = 1
        context.discoveredDevicesCount = 2
        return context
    }()
}
