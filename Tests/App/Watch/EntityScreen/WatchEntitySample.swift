import Foundation
import HAKit
@testable import Shared

/// An entity as the server would report it, for the tests of the watch's entity screens: one for
/// each kind of screen a domain or a device class gets.
struct WatchEntitySample {
    let name: String
    let entityId: String
    let state: String
    var attributes: [String: Any] = [:]
    var isAlternate = false
    var isStale = false
    /// The entity's states over the last day, each with how many hours ago it began.
    var history: [(state: String, hoursAgo: Double)] = []
    var forecast: [WatchEntityForecast] = []

    static let now = Date(timeIntervalSince1970: 1_798_725_600)
    static let locale = Locale(identifier: "en_US")
    static let timeZone = TimeZone(identifier: "UTC")!

    var entity: HAEntity {
        try! HAEntity(
            entityId: entityId,
            state: state,
            lastChanged: Self.now.addingTimeInterval(-7200),
            lastUpdated: Self.now.addingTimeInterval(-60),
            attributes: attributes,
            context: .init(id: "", userId: "", parentId: "")
        )
    }

    var builder: WatchEntityScreenBuilder {
        WatchEntityScreenBuilder(
            entity: entity,
            now: Self.now,
            locale: Self.locale,
            timeZone: Self.timeZone,
            history: history.isEmpty ? nil : WatchEntityHistory(
                entries: history.map { .init(state: $0.state, date: Self.now.addingTimeInterval(-$0.hoursAgo * 3600)) },
                start: Self.now.addingTimeInterval(-WatchEntityHistory.span),
                end: Self.now
            ),
            isStale: isStale,
            isAlternate: isAlternate,
            forecast: forecast,
            componentIcons: Self.componentIcons
        )
    }

    var screen: WatchEntityScreen {
        builder.screen()
    }

    /// The server's icons for the device classes the samples use, in the form `frontend/get_icons`
    /// sends them.
    static let componentIcons: EntityComponentIconsMap = {
        let json = """
        {
          "binary_sensor": {
            "_": {"default": "mdi:radiobox-blank", "state": {"on": "mdi:checkbox-marked-circle"}},
            "door": {"default": "mdi:door-closed", "state": {"on": "mdi:door-open"}},
            "window": {"default": "mdi:window-closed", "state": {"on": "mdi:window-open"}},
            "motion": {"default": "mdi:motion-sensor-off", "state": {"on": "mdi:motion-sensor"}},
            "smoke": {"default": "mdi:smoke-detector-variant", "state": {"on": "mdi:smoke-detector-variant-alert"}},
            "moisture": {"default": "mdi:water-off", "state": {"on": "mdi:water"}}
          },
          "sensor": {
            "_": {"default": "mdi:eye"},
            "temperature": {"default": "mdi:thermometer"},
            "power": {"default": "mdi:flash"},
            "energy": {"default": "mdi:lightning-bolt"},
            "battery": {"default": "mdi:battery"},
            "enum": {"default": "mdi:washing-machine"}
          },
          "event": {"doorbell": {"default": "mdi:doorbell"}}
        }
        """
        return try! JSONDecoder().decode(EntityComponentIconsMap.self, from: Data(json.utf8))
    }()

    static func named(_ name: String) -> WatchEntitySample {
        all.first { $0.name == name }!
    }

    static var all: [WatchEntitySample] {
        lights + toggles + covers + locks + climates + machines + media + alarms + sensors + binarySensors
            + helpers + others + undrawn
    }

    // MARK: - Samples

    /// Samples whose screen looks like another one's, so they have no picture of their own.
    static let undrawn: [WatchEntitySample] = [
        .init(name: "alarm-text-code", entityId: "alarm_control_panel.home", state: "armed_home", attributes: [
            "supported_features": 3, "code_format": "text",
        ]),
    ]

    static let lights: [WatchEntitySample] = [
        .init(name: "light", entityId: "light.living_room", state: "on", attributes: [
            "supported_color_modes": ["color_temp", "xy"], "color_mode": "color_temp", "brightness": 110,
            "color_temp_kelvin": 3500, "min_color_temp_kelvin": 2000, "max_color_temp_kelvin": 6500,
            "rgb_color": [255, 201, 138], "hs_color": [32.0, 46.0],
        ]),
        .init(name: "light-full", entityId: "light.living_room", state: "on", attributes: [
            "supported_color_modes": ["xy"], "color_mode": "xy", "brightness": 255, "rgb_color": [127, 172, 255],
        ]),
        .init(name: "light-off", entityId: "light.living_room", state: "off", attributes: [
            "supported_color_modes": ["color_temp", "xy"], "min_color_temp_kelvin": 2000,
            "max_color_temp_kelvin": 6500,
        ]),
        .init(name: "light-brightness-only", entityId: "light.hallway", state: "on", attributes: [
            "supported_color_modes": ["brightness"], "color_mode": "brightness", "brightness": 51,
        ]),
        .init(name: "light-on-off", entityId: "light.porch", state: "on", attributes: [
            "supported_color_modes": ["onoff"], "color_mode": "onoff",
        ]),
        .init(name: "light-stale", entityId: "light.hallway", state: "on", attributes: [
            "supported_color_modes": ["brightness"], "brightness": 128,
        ], isStale: true),
        .init(name: "fan", entityId: "fan.bedroom", state: "on", attributes: [
            "supported_features": 11, "percentage": 50, "percentage_step": 1, "oscillating": false,
            "preset_modes": ["auto", "sleep"], "preset_mode": "auto",
        ]),
        .init(name: "fan-steps", entityId: "fan.bedroom", state: "on", attributes: [
            "supported_features": 3, "percentage": 66.67, "percentage_step": 33.33, "oscillating": true,
        ]),
        .init(name: "fan-off", entityId: "fan.bedroom", state: "off", attributes: [
            "supported_features": 1, "percentage": 0, "percentage_step": 25,
        ]),
        .init(name: "fan-on-off", entityId: "fan.attic", state: "on", attributes: ["supported_features": 0]),
    ]

    static let toggles: [WatchEntitySample] = [
        .init(name: "switch", entityId: "switch.coffee_maker", state: "on", attributes: ["device_class": "switch"]),
        .init(name: "outlet-off", entityId: "switch.desk", state: "off", attributes: ["device_class": "outlet"]),
        .init(name: "input-boolean", entityId: "input_boolean.guests", state: "on"),
        .init(name: "siren", entityId: "siren.alarm", state: "on"),
        .init(name: "group", entityId: "group.downstairs", state: "on", attributes: [
            "entity_id": ["light.a", "light.b"],
        ]),
        .init(name: "automation", entityId: "automation.wake_up", state: "on", attributes: [
            "last_triggered": "2026-12-31T07:30:00+00:00",
        ]),
    ]

    static let covers: [WatchEntitySample] = [
        .init(name: "cover-blind", entityId: "cover.blind", state: "open", attributes: [
            "device_class": "blind", "supported_features": 255, "current_position": 60, "current_tilt_position": 25,
        ]),
        .init(name: "cover-tilt", entityId: "cover.blind", state: "open", attributes: [
            "device_class": "blind", "supported_features": 255, "current_position": 60, "current_tilt_position": 25,
        ], isAlternate: true),
        .init(name: "cover-shade-open", entityId: "cover.shade", state: "open", attributes: [
            "device_class": "shade", "supported_features": 15, "current_position": 100,
        ]),
        .init(name: "cover-shutter-closed", entityId: "cover.shutter", state: "closed", attributes: [
            "device_class": "shutter", "supported_features": 15, "current_position": 0,
        ]),
        .init(name: "cover-curtain", entityId: "cover.curtains", state: "open", attributes: [
            "device_class": "curtain", "supported_features": 15, "current_position": 50,
        ]),
        .init(name: "cover-awning", entityId: "cover.awning", state: "open", attributes: [
            "device_class": "awning", "supported_features": 15, "current_position": 70,
        ]),
        .init(name: "cover-garage-closed", entityId: "cover.garage", state: "closed", attributes: [
            "device_class": "garage", "supported_features": 11,
        ]),
        .init(name: "cover-garage-opening", entityId: "cover.garage", state: "opening", attributes: [
            "device_class": "garage", "supported_features": 11,
        ]),
        .init(name: "cover-gate-open", entityId: "cover.gate", state: "open", attributes: [
            "device_class": "gate", "supported_features": 3,
        ]),
        .init(name: "valve", entityId: "valve.garden", state: "open", attributes: [
            "device_class": "water", "supported_features": 15, "current_position": 80,
        ]),
        .init(name: "valve-open", entityId: "valve.gas", state: "open", attributes: [
            "device_class": "gas", "supported_features": 11,
        ]),
    ]

    static let locks: [WatchEntitySample] = [
        .init(name: "lock-locked", entityId: "lock.front_door", state: "locked", attributes: ["supported_features": 1]),
        .init(name: "lock-unlocked", entityId: "lock.front_door", state: "unlocked", attributes: [
            "supported_features": 1, "friendly_name": "Front door",
        ]),
        .init(name: "lock-unlocking", entityId: "lock.front_door", state: "unlocking"),
        .init(name: "lock-locking", entityId: "lock.front_door", state: "locking"),
        .init(name: "lock-jammed", entityId: "lock.front_door", state: "jammed"),
    ]

    private static let climateModes: [String: Any] = [
        "hvac_modes": ["off", "heat", "cool", "heat_cool"], "min_temp": 7, "max_temp": 35, "target_temp_step": 0.5,
        "fan_modes": ["auto", "low", "high"], "fan_mode": "auto", "preset_modes": ["home", "away"],
        "preset_mode": "home", "swing_modes": ["off", "on"], "swing_mode": "off",
    ]

    static let climates: [WatchEntitySample] = [
        .init(name: "climate-heat", entityId: "climate.thermostat", state: "heat", attributes: climateModes.merging([
            "current_temperature": 20.4, "temperature": 21.5, "hvac_action": "heating", "supported_features": 441,
        ]) { $1 }),
        .init(name: "climate-cool", entityId: "climate.bedroom", state: "cool", attributes: climateModes.merging([
            "current_temperature": 25.1, "temperature": 23, "hvac_action": "cooling", "supported_features": 953,
            "target_temp_step": 1, "swing_horizontal_modes": ["off", "on"], "swing_horizontal_mode": "on",
        ]) { $1 }),
        .init(
            name: "climate-range-low",
            entityId: "climate.thermostat",
            state: "heat_cool",
            attributes: climateModes
                .merging([
                    "current_temperature": 22.3, "target_temp_low": 20, "target_temp_high": 24, "hvac_action": "idle",
                    "supported_features": 410,
                ]) { $1 }
        ),
        .init(
            name: "climate-range-high",
            entityId: "climate.thermostat",
            state: "heat_cool",
            attributes: climateModes
                .merging([
                    "current_temperature": 22.3, "target_temp_low": 20, "target_temp_high": 24, "hvac_action": "idle",
                    "supported_features": 410,
                ]) { $1 },
            isAlternate: true
        ),
        .init(name: "climate-off", entityId: "climate.thermostat", state: "off", attributes: climateModes.merging([
            "current_temperature": 19.6, "supported_features": 409,
        ]) { $1 }),
        .init(name: "climate-fan-only", entityId: "climate.office", state: "fan_only", attributes: [
            "hvac_modes": ["off", "fan_only", "dry"], "supported_features": 0,
        ]),
        .init(name: "water-heater", entityId: "water_heater.boiler", state: "electric", attributes: [
            "supported_features": 3, "temperature": 55, "current_temperature": 48, "min_temp": 30, "max_temp": 70,
            "operation_list": ["eco", "electric", "off"],
        ]),
        .init(name: "water-heater-off", entityId: "water_heater.boiler", state: "off", attributes: [
            "supported_features": 3, "temperature": 55, "operation_list": ["eco", "electric", "off"],
        ]),
        .init(name: "humidifier", entityId: "humidifier.bedroom", state: "on", attributes: [
            "supported_features": 1, "humidity": 50, "current_humidity": 41, "min_humidity": 30, "max_humidity": 80,
            "available_modes": ["normal", "eco"], "mode": "normal", "device_class": "humidifier",
        ]),
        .init(name: "humidifier-off", entityId: "humidifier.bedroom", state: "off", attributes: [
            "supported_features": 0, "humidity": 50,
        ]),
    ]

    static let machines: [WatchEntitySample] = [
        .init(name: "vacuum-cleaning", entityId: "vacuum.downstairs", state: "cleaning", attributes: [
            "supported_features": 25212, "battery_level": 80, "fan_speed": "medium",
            "fan_speed_list": ["quiet", "medium", "max"],
        ]),
        .init(name: "vacuum-docked", entityId: "vacuum.downstairs", state: "docked", attributes: [
            "supported_features": 8220, "battery_level": 100,
        ]),
        .init(name: "mower-mowing", entityId: "lawn_mower.garden", state: "mowing", attributes: [
            "supported_features": 7, "battery_level": 63,
        ]),
        .init(name: "mower-docked", entityId: "lawn_mower.garden", state: "docked", attributes: [
            "supported_features": 5,
        ]),
        .init(name: "button", entityId: "button.restart_router", state: "2026-12-29T10:00:00+00:00", attributes: [
            "device_class": "restart",
        ]),
        .init(name: "scene", entityId: "scene.movie_night", state: "unknown"),
        .init(name: "script", entityId: "script.goodnight", state: "off", attributes: [
            "last_triggered": "2026-12-30T22:00:00+00:00",
        ]),
        .init(name: "script-running", entityId: "script.goodnight", state: "on"),
    ]

    private static let player: [String: Any] = [
        "supported_features": 118_205, "volume_level": 0.4, "is_volume_muted": false,
        "source_list": ["Radio", "TV"], "source": "Radio", "sound_mode_list": ["Music", "Movie"],
        "sound_mode": "Music", "shuffle": false,
    ]

    static let media: [WatchEntitySample] = [
        .init(name: "media-speaker", entityId: "media_player.kitchen", state: "playing", attributes: player.merging([
            "device_class": "speaker", "media_title": "Blue in Green", "media_artist": "Miles Davis",
            "media_duration": 340, "media_position": 115,
        ]) { $1 }),
        .init(name: "media-tv", entityId: "media_player.tv", state: "playing", attributes: [
            "device_class": "tv", "supported_features": 397, "media_title": "Evening news", "app_name": "Live TV",
            "is_volume_muted": true, "volume_level": 0.2,
        ]),
        .init(name: "media-tv-off", entityId: "media_player.tv", state: "off", attributes: [
            "device_class": "tv", "supported_features": 397,
        ]),
        .init(name: "media-receiver", entityId: "media_player.receiver", state: "on", attributes: player.merging([
            "device_class": "receiver", "volume_level": 0.42,
        ]) { $1 }),
        .init(
            name: "media-idle",
            entityId: "media_player.bedroom",
            state: "idle",
            attributes: ["supported_features": 1]
        ),
        .init(name: "camera", entityId: "camera.driveway", state: "idle"),
        .init(name: "image", entityId: "image.doorbell", state: "2026-12-31T10:00:00+00:00"),
    ]

    static let alarms: [WatchEntitySample] = [
        .init(name: "alarm-disarmed", entityId: "alarm_control_panel.home", state: "disarmed", attributes: [
            "supported_features": 55, "code_format": "number", "code_arm_required": false,
        ]),
        .init(name: "alarm-armed", entityId: "alarm_control_panel.home", state: "armed_away", attributes: [
            "supported_features": 39, "code_format": "number",
        ]),
        .init(name: "alarm-triggered", entityId: "alarm_control_panel.home", state: "triggered", attributes: [
            "supported_features": 39,
        ]),
        .init(name: "alarm-code-to-arm", entityId: "alarm_control_panel.home", state: "disarmed", attributes: [
            "supported_features": 3, "code_format": "number", "code_arm_required": true,
        ]),
    ]

    private static let dayOfValues: [(state: String, hoursAgo: Double)] = [
        ("19.2", 23), ("18.6", 20), ("18.2", 17), ("19.0", 14), ("20.6", 11), ("21.6", 8), ("22.6", 5), ("22.0", 3),
        ("21.4", 1),
    ]

    static let sensors: [WatchEntitySample] = [
        .init(name: "sensor-temperature", entityId: "sensor.living_room", state: "21.4", attributes: [
            "device_class": "temperature", "unit_of_measurement": "°C", "state_class": "measurement",
        ], history: dayOfValues),
        .init(name: "sensor-power-no-history", entityId: "sensor.power", state: "342", attributes: [
            "device_class": "power", "unit_of_measurement": "W", "state_class": "measurement",
        ], isStale: true),
        .init(name: "sensor-energy", entityId: "sensor.energy", state: "1254.4", attributes: [
            "device_class": "energy", "unit_of_measurement": "kWh", "state_class": "total_increasing",
        ], history: [
            ("1249.0", 23), ("1249.4", 19), ("1250.1", 15), ("1251.5", 11), ("1252.0", 7), ("1253.9", 3), ("1254.4", 1),
        ]),
        .init(name: "sensor-battery", entityId: "sensor.door_battery", state: "82", attributes: [
            "device_class": "battery", "unit_of_measurement": "%",
        ]),
        .init(name: "sensor-battery-medium", entityId: "sensor.door_battery", state: "45", attributes: [
            "device_class": "battery", "unit_of_measurement": "%",
        ]),
        .init(name: "sensor-battery-low", entityId: "sensor.door_battery", state: "12", attributes: [
            "device_class": "battery", "unit_of_measurement": "%",
        ]),
        .init(name: "sensor-enum", entityId: "sensor.washer", state: "rinsing", attributes: [
            "device_class": "enum", "options": ["idle", "washing", "rinsing"],
        ], history: [("idle", 24), ("rinsing", 20), ("idle", 19), ("washing", 3), ("rinsing", 1)]),
        .init(name: "sensor-text", entityId: "sensor.mailbox", state: "Empty", isStale: true),
    ]

    static let binarySensors: [WatchEntitySample] = [
        .init(name: "binary-door-open", entityId: "binary_sensor.front_door", state: "on", attributes: [
            "device_class": "door",
        ], history: [("off", 24), ("on", 16), ("off", 15.8), ("on", 7), ("off", 6.5), ("on", 0.1)]),
        .init(name: "binary-window-closed", entityId: "binary_sensor.bedroom", state: "off", attributes: [
            "device_class": "window",
        ], history: [("off", 24), ("on", 16), ("off", 13)]),
        .init(name: "binary-motion", entityId: "binary_sensor.hallway", state: "on", attributes: [
            "device_class": "motion",
        ]),
        .init(name: "binary-smoke", entityId: "binary_sensor.kitchen", state: "on", attributes: [
            "device_class": "smoke",
        ]),
        .init(name: "binary-moisture-dry", entityId: "binary_sensor.sink", state: "off", attributes: [
            "device_class": "moisture",
        ]),
    ]

    static let helpers: [WatchEntitySample] = [
        .init(name: "number", entityId: "number.bass", state: "45", attributes: [
            "min": 0, "max": 100, "step": 5, "unit_of_measurement": "%",
        ]),
        .init(name: "number-unknown", entityId: "input_number.target", state: "unknown"),
        .init(name: "counter", entityId: "counter.coffees", state: "7"),
        .init(name: "select", entityId: "input_select.house_mode", state: "Home", attributes: [
            "options": ["Home", "Away", "Guests"], "friendly_name": "House mode",
        ]),
        .init(name: "text", entityId: "input_text.note", state: "Back at six"),
        .init(name: "time", entityId: "input_datetime.wake_up", state: "07:30:00", attributes: [
            "has_date": false, "has_time": true,
        ]),
        .init(name: "date", entityId: "date.holiday", state: "2027-02-14"),
        .init(name: "datetime", entityId: "input_datetime.party", state: "2027-01-02 20:00:00", attributes: [
            "has_date": true, "has_time": true,
        ]),
        .init(name: "datetime-unknown", entityId: "datetime.next", state: "unknown"),
        .init(name: "timer-active", entityId: "timer.laundry", state: "active", attributes: [
            "duration": "1:00:00", "finishes_at": "2026-12-31T14:52:34+00:00",
        ]),
        .init(name: "timer-paused", entityId: "timer.laundry", state: "paused", attributes: [
            "duration": "2:00:00", "remaining": "1:05:00",
        ]),
        .init(name: "timer-idle", entityId: "timer.laundry", state: "idle", attributes: ["duration": "0:30:00"]),
    ]

    static let others: [WatchEntitySample] = [
        .init(name: "update-available", entityId: "update.core", state: "on", attributes: [
            "installed_version": "2026.12.4", "latest_version": "2027.1.0", "supported_features": 21,
            "in_progress": false,
        ]),
        .init(name: "update-installing", entityId: "update.core", state: "on", attributes: [
            "installed_version": "2026.12.4", "latest_version": "2027.1.0", "in_progress": true,
            "update_percentage": 42,
        ]),
        .init(name: "update-installing-unknown", entityId: "update.core", state: "on", attributes: [
            "latest_version": "2027.1.0", "in_progress": true,
        ]),
        .init(name: "update-none", entityId: "update.core", state: "off", attributes: [
            "installed_version": "2026.12.4", "latest_version": "2026.12.4",
        ]),
        .init(name: "person-home", entityId: "person.anna", state: "home", attributes: [
            "friendly_name": "Anna",
        ], history: [("home", 24), ("not_home", 15), ("home", 6)]),
        .init(name: "tracker-away", entityId: "device_tracker.phone", state: "not_home"),
        .init(name: "weather", entityId: "weather.home", state: "partlycloudy", attributes: [
            "temperature": 12, "temperature_unit": "°C",
        ], forecast: [
            .init(date: now.addingTimeInterval(-3600), condition: "sunny", temperature: 13),
            .init(date: now.addingTimeInterval(3600), condition: "cloudy", temperature: 11),
            .init(date: now.addingTimeInterval(7200), condition: "rainy", temperature: 10),
            .init(date: now.addingTimeInterval(10800), condition: "clear-night", temperature: 9),
            .init(date: now.addingTimeInterval(14400), condition: "snowy", temperature: 8),
            .init(date: now.addingTimeInterval(18000), condition: "fog", temperature: 8),
        ]),
        .init(name: "weather-no-forecast", entityId: "weather.home", state: "sunny", attributes: ["temperature": 21.5]),
        .init(name: "sun", entityId: "sun.sun", state: "above_horizon"),
        .init(name: "event", entityId: "event.doorbell", state: "2026-12-31T13:48:00+00:00", attributes: [
            "device_class": "doorbell", "event_type": "ring",
        ]),
        .init(name: "unavailable", entityId: "switch.dishwasher", state: "unavailable"),
    ]
}
