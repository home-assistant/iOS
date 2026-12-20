import Foundation
import HADashboardUI
import HAKit

/// The preview home of `DashboardPreviewFixtures`, with the entities a few features need besides
/// (a vacuum, a mower, a counter, a number, a select, a thermostat with modes, a fan with presets,
/// a player that plays, lights with colours, a humidifier, a timer, a weather entity with a
/// forecast), in UTC, for the snapshot tests.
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
        // Colour temperature and colours, showing a colour.
        DashboardPreviewFixtures.entity("light.desk", "on", [
            "friendly_name": "Desk lamp",
            "brightness": 200,
            "supported_color_modes": ["color_temp", "hs"],
            "color_mode": "hs",
            "hs_color": [30, 70],
            "rgb_color": [255, 166, 77],
            "min_color_temp_kelvin": 2200,
            "max_color_temp_kelvin": 6500,
        ]),
        DashboardPreviewFixtures.entity("light.reading", "on", [
            "friendly_name": "Reading light",
            "brightness": 180,
            "supported_color_modes": ["color_temp"],
            "color_mode": "color_temp",
            "color_temp_kelvin": 3500,
            "min_color_temp_kelvin": 2200,
            "max_color_temp_kelvin": 6500,
        ]),
        DashboardPreviewFixtures.entity("media_player.bedroom", "playing", [
            "friendly_name": "Bedroom speaker",
            "media_title": "Night Drive",
            "volume_level": 0.35,
            "is_volume_muted": false,
            // Volume set and mute.
            "supported_features": 4 | 8,
        ]),
        DashboardPreviewFixtures.entity("fan.desk", "on", [
            "friendly_name": "Desk fan",
            "direction": "forward",
            "oscillating": true,
            // Oscillate and direction.
            "supported_features": 2 | 4,
        ]),
        DashboardPreviewFixtures.entity("humidifier.bedroom", "on", [
            "friendly_name": "Bedroom humidifier",
            "humidity": 45,
            "min_humidity": 30,
            "max_humidity": 80,
            "device_class": "humidifier",
        ]),
        DashboardPreviewFixtures.entity("timer.laundry", "paused", [
            "friendly_name": "Laundry",
            "duration": "0:30:00",
            "remaining": "0:12:00",
        ]),
        // A daily forecast.
        DashboardPreviewFixtures.entity("weather.forecast", "rainy", [
            "friendly_name": "Forecast",
            "temperature": 14,
            "temperature_unit": "°C",
            "precipitation_unit": "mm",
            "supported_features": 1,
        ]),
    ].compactMap { $0 }

    /// The saved favourites of `light.desk`, one of each form, and the presets of `timer.laundry`:
    /// what their registry entries keep.
    static let entitySettings: [String: HADashboardValue] = [
        "light.desk": HADashboardValue(any: ["options": ["light": ["favorite_colors": [
            ["color_temp_kelvin": 2700],
            ["hs_color": [200, 80]],
            ["rgb_color": [255, 64, 64]],
            ["rgbw_color": [0, 0, 255, 100]],
            ["rgbww_color": [0, 200, 0, 60, 60]],
        ]]]]),
        "timer.laundry": HADashboardValue(any: ["options": ["timer": ["presets": [60, 300, 1800, 5400]]]]),
    ]

    /// A week of daily forecast from Monday 14 December 2026.
    static let forecast: [HADashboardValue] = [
        (22, 12, 0, 10), (17, 7, 2.5, 40), (15, 9, 12, 90), (19, 10, 0.4, 20), (21, 13, 0, 0), (16, 6, 6, 70),
        (18, 8, 1, 30),
    ].enumerated().map { day, values in
        HADashboardValue(any: [
            "datetime": "2026-12-\(14 + day)T12:00:00+00:00",
            "condition": "rainy",
            "temperature": values.0,
            "templow": values.1,
            "precipitation": values.2,
            "precipitation_probability": values.3,
        ])
    }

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
        context.loadEntitySettings = { entitySettings[$0] }
        context.forecasts = { entityId, type in
            AsyncStream { continuation in
                if entityId == "weather.forecast", type == "daily" {
                    continuation.yield(forecast)
                }
                continuation.finish()
            }
        }
        return context
    }()
}
