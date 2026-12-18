import Foundation
@testable import HADashboardRuntime
import HAKit

/// A family house as a server would answer for it: two floors of rooms with lights, climate,
/// covers, locks, media and sensors, the summary panels, and what the user saved in the frontend.
///
/// What the snapshot tests generate dashboards and read entities from.
enum ServerFixtures {
    private typealias Key = DashboardServerData.Key

    /// What the server says about itself and who is asking.
    static let server: [String: HADashboardValue] = [
        Key.config: [
            "components": ["light", "climate", "cover", "lock", "media_player", "sensor", "energy", "person"],
            "state": "RUNNING",
            "recovery_mode": false,
            "unit_system": ["temperature": "°C", "length": "km"],
            "time_zone": "UTC",
            "currency": "EUR",
        ],
        Key.user: ["id": "user-1", "name": "Alex", "is_admin": true],
    ]

    /// The registries and settings.
    static let registries: [String: HADashboardValue] = [
        Key.floors: [
            ["floor_id": "ground", "name": "Ground floor", "level": 0],
            ["floor_id": "first", "name": "First floor", "level": 1],
        ],
        Key.areas: [
            [
                "area_id": "living_room", "name": "Living room", "icon": "mdi:sofa", "floor_id": "ground",
                "temperature_entity_id": "sensor.living_room_temperature",
                "humidity_entity_id": "sensor.living_room_humidity",
            ],
            ["area_id": "kitchen", "name": "Kitchen", "icon": "mdi:silverware-fork-knife", "floor_id": "ground"],
            ["area_id": "hallway", "name": "Hallway", "floor_id": "ground"],
            ["area_id": "bedroom", "name": "Bedroom", "icon": "mdi:bed", "floor_id": "first"],
            ["area_id": "office", "name": "Office", "icon": "mdi:desk", "floor_id": "first"],
            ["area_id": "garden", "name": "Garden", "icon": "mdi:flower"],
        ],
        Key.devices: [
            ["id": "hue-1", "name": "Hue bulb", "name_by_user": "Ceiling", "area_id": "living_room"],
            ["id": "tv", "name": "Living room TV", "area_id": "living_room"],
            ["id": "thermostat", "name": "Thermostat", "area_id": "living_room"],
            ["id": "coffee", "name": "Coffee machine", "area_id": "kitchen"],
            ["id": "door-lock", "name": "Front door lock", "area_id": "hallway"],
            ["id": "blinds", "name": "Bedroom blinds", "area_id": "bedroom"],
            ["id": "mower", "name": "Mower", "area_id": "garden"],
        ],
        Key.entities: [
            "entity_categories": ["0": "config", "1": "diagnostic"],
            "entities": [
                ["ei": "light.ceiling", "di": "hue-1", "pl": "hue", "hn": true],
                ["ei": "light.floor_lamp", "ai": "living_room", "pl": "hue"],
                ["ei": "light.kitchen", "ai": "kitchen", "pl": "hue"],
                ["ei": "light.bedside", "ai": "bedroom", "pl": "hue"],
                ["ei": "light.desk", "ai": "office", "pl": "hue"],
                ["ei": "light.garden", "ai": "garden", "pl": "hue"],
                ["ei": "climate.living_room", "di": "thermostat", "pl": "ecobee", "hn": true],
                ["ei": "sensor.living_room_temperature", "ai": "living_room", "pl": "zha"],
                ["ei": "sensor.living_room_humidity", "ai": "living_room", "pl": "zha"],
                ["ei": "media_player.tv", "di": "tv", "pl": "cast", "hn": true],
                ["ei": "switch.coffee_machine", "di": "coffee", "pl": "shelly", "hn": true, "en": "Power"],
                [
                    "ei": "sensor.coffee_machine_power",
                    "di": "coffee",
                    "pl": "shelly",
                    "hn": true,
                    "en": "Power use",
                    "ec": "1",
                ],
                ["ei": "lock.front_door", "di": "door-lock", "pl": "nuki", "hn": true],
                ["ei": "binary_sensor.front_door", "ai": "hallway", "pl": "zha"],
                ["ei": "cover.bedroom_blinds", "di": "blinds", "pl": "somfy", "hn": true],
                ["ei": "lawn_mower.mower", "di": "mower", "pl": "husqvarna", "hn": true],
                ["ei": "sensor.mower_battery", "di": "mower", "pl": "husqvarna", "hn": true, "en": "Battery"],
                ["ei": "binary_sensor.smoke", "ai": "hallway", "pl": "zha"],
                ["ei": "alarm_control_panel.home", "ai": "hallway", "pl": "manual"],
                ["ei": "person.alex", "pl": "person"],
                ["ei": "weather.home", "pl": "met"],
            ],
        ],
        Key.panels: [
            "lovelace": ["component_name": "lovelace", "title": "Overview"],
            "light": ["component_name": "light"],
            "climate": ["component_name": "climate"],
            "security": ["component_name": "security"],
            "maintenance": ["component_name": "maintenance"],
            "energy": ["component_name": "energy"],
            "map": ["component_name": "map"],
        ],
        Key.systemData: [
            "home": ["favorite_entities": ["light.ceiling", "climate.living_room", "lock.front_door"]],
            "security": ["alert_entities": ["binary_sensor.smoke"]],
        ],
        Key.locale: ["language": "en", "time_zone": "server"],
    ]

    /// Every entity's state.
    static let states: [HAEntity] = [
        Fixtures.entity("light.ceiling", "on", [
            "friendly_name": "Ceiling", "brightness": 180, "supported_color_modes": ["brightness"],
        ]),
        Fixtures.entity("light.floor_lamp", "off", ["friendly_name": "Floor lamp", "supported_color_modes": ["onoff"]]),
        Fixtures.entity("light.kitchen", "on", ["friendly_name": "Kitchen lights", "supported_color_modes": ["onoff"]]),
        Fixtures.entity("light.bedside", "off", ["friendly_name": "Bedside lamp", "supported_color_modes": ["onoff"]]),
        Fixtures.entity("light.desk", "off", ["friendly_name": "Desk lamp", "supported_color_modes": ["onoff"]]),
        Fixtures.entity("light.garden", "unavailable", ["friendly_name": "Garden lights"]),
        Fixtures.entity("climate.living_room", "heat", [
            "friendly_name": "Thermostat", "current_temperature": 20.5, "temperature": 21,
            "hvac_modes": ["off", "heat"], "hvac_action": "heating", "supported_features": 1,
        ]),
        Fixtures.entity("sensor.living_room_temperature", "20.5", [
            "friendly_name": "Living room temperature", "device_class": "temperature",
            "unit_of_measurement": "°C", "state_class": "measurement",
        ]),
        Fixtures.entity("sensor.living_room_humidity", "47", [
            "friendly_name": "Living room humidity", "device_class": "humidity",
            "unit_of_measurement": "%", "state_class": "measurement",
        ]),
        Fixtures.entity("media_player.tv", "playing", [
            "friendly_name": "Living room TV", "media_title": "Nature documentary", "supported_features": 16385,
        ]),
        Fixtures.entity("switch.coffee_machine", "on", ["friendly_name": "Coffee machine Power"]),
        Fixtures.entity("sensor.coffee_machine_power", "1450", [
            "friendly_name": "Coffee machine Power use", "device_class": "power", "unit_of_measurement": "W",
        ]),
        Fixtures.entity("lock.front_door", "locked", ["friendly_name": "Front door lock"]),
        Fixtures.entity("binary_sensor.front_door", "off", ["friendly_name": "Front door", "device_class": "door"]),
        Fixtures.entity("cover.bedroom_blinds", "closed", [
            "friendly_name": "Bedroom blinds", "device_class": "blind", "current_position": 0, "supported_features": 15,
        ]),
        Fixtures.entity("lawn_mower.mower", "docked", ["friendly_name": "Mower", "supported_features": 7]),
        Fixtures.entity("sensor.mower_battery", "18", [
            "friendly_name": "Mower Battery", "device_class": "battery", "unit_of_measurement": "%",
        ]),
        Fixtures.entity("binary_sensor.smoke", "off", ["friendly_name": "Smoke", "device_class": "smoke"]),
        Fixtures.entity("alarm_control_panel.home", "armed_home", [
            "friendly_name": "Alarm", "supported_features": 3, "code_arm_required": false,
        ]),
        Fixtures.entity("person.alex", "home", ["friendly_name": "Alex"]),
        Fixtures.entity("weather.home", "rainy", [
            "friendly_name": "Home", "temperature": 12, "temperature_unit": "°C",
        ]),
    ].compactMap { $0 }

    static var data: DashboardServerData {
        var data = DashboardServerData()
        data.applyServer(server)
        data.applyRegistries(registries)
        return data
    }

    /// A context over the house's states, before anything was generated.
    @MainActor
    static func context() -> DashboardContext {
        DashboardContext(states: DashboardStateStore(entities: states))
    }
}
