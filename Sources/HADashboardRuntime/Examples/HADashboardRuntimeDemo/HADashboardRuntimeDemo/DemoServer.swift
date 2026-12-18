import Foundation
import HADashboardRuntime
import HAKit

/// The servers the demo can pretend to talk to: what each answers, by the names the runtime keeps
/// answers under, and its entities' states.
enum DemoServer: String, CaseIterable, Identifiable {
    case familyHouse = "family_house"
    case flat
    case starting

    private typealias Key = DashboardServerData.Key

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .familyHouse: "Family house"
        case .flat: "Small flat"
        case .starting: "Server still starting"
        }
    }

    /// What the server says about itself and who is asking.
    var server: [String: HADashboardValue] {
        [
            Key.config: [
                "components": ["light", "climate", "cover", "lock", "media_player", "sensor", "person"],
                "state": self == .starting ? "NOT_RUNNING" : "RUNNING",
                "unit_system": ["temperature": "°C"],
                "time_zone": "Europe/Amsterdam",
                "currency": "EUR",
            ],
            Key.user: ["id": "demo", "name": "Alex", "is_admin": true],
        ]
    }

    /// The registries and what the user saved in the frontend.
    var registries: [String: HADashboardValue] {
        switch self {
        case .familyHouse, .starting:
            [
                Key.floors: [
                    ["floor_id": "ground", "name": "Ground floor", "level": 0],
                    ["floor_id": "first", "name": "First floor", "level": 1],
                ],
                Key.areas: [
                    [
                        "area_id": "living_room", "name": "Living room", "icon": "mdi:sofa", "floor_id": "ground",
                        "temperature_entity_id": "sensor.living_room_temperature",
                    ],
                    ["area_id": "kitchen", "name": "Kitchen", "floor_id": "ground"],
                    ["area_id": "hallway", "name": "Hallway", "floor_id": "ground"],
                    ["area_id": "bedroom", "name": "Bedroom", "icon": "mdi:bed", "floor_id": "first"],
                ],
                Key.devices: [
                    ["id": "tv", "name": "Living room TV", "area_id": "living_room"],
                    ["id": "coffee", "name": "Coffee machine", "area_id": "kitchen"],
                ],
                Key.entities: ["entities": [
                    ["ei": "light.ceiling", "ai": "living_room"],
                    ["ei": "light.floor_lamp", "ai": "living_room"],
                    ["ei": "climate.living_room", "ai": "living_room"],
                    ["ei": "sensor.living_room_temperature", "ai": "living_room"],
                    ["ei": "media_player.tv", "di": "tv", "hn": true],
                    ["ei": "switch.coffee_machine", "di": "coffee", "hn": true, "en": "Power"],
                    ["ei": "lock.front_door", "ai": "hallway"],
                    ["ei": "binary_sensor.smoke", "ai": "hallway"],
                    ["ei": "cover.bedroom_blinds", "ai": "bedroom"],
                    ["ei": "light.bedside", "ai": "bedroom"],
                ]],
                Key.panels: [
                    "light": ["component_name": "light"],
                    "climate": ["component_name": "climate"],
                    "security": ["component_name": "security"],
                    "maintenance": ["component_name": "maintenance"],
                ],
                Key.systemData: [
                    "home": ["favorite_entities": ["light.ceiling", "lock.front_door"]],
                    "security": ["alert_entities": ["binary_sensor.smoke"]],
                ],
            ]
        case .flat:
            [
                Key.areas: [["area_id": "studio", "name": "Studio", "icon": "mdi:home"]],
                Key.entities: ["entities": [
                    ["ei": "light.studio", "ai": "studio"],
                    ["ei": "sensor.studio_temperature", "ai": "studio"],
                    ["ei": "switch.kettle", "ai": "studio"],
                ]],
                Key.panels: ["light": ["component_name": "light"]],
            ]
        }
    }

    /// Every entity's state.
    var states: [HAEntity] {
        let values: [(String, String, [String: Any])] = switch self {
        case .familyHouse, .starting:
            [
                ("light.ceiling", "on", ["friendly_name": "Ceiling light", "brightness": 180]),
                ("light.floor_lamp", "off", ["friendly_name": "Floor lamp"]),
                ("climate.living_room", "heat", [
                    "friendly_name": "Thermostat", "current_temperature": 20.5, "temperature": 21,
                    "hvac_modes": ["off", "heat"], "hvac_action": "heating",
                ]),
                ("sensor.living_room_temperature", "20.5", [
                    "friendly_name": "Living room temperature", "device_class": "temperature",
                    "unit_of_measurement": "°C",
                ]),
                ("media_player.tv", "playing", ["friendly_name": "Living room TV", "media_title": "News"]),
                ("switch.coffee_machine", "on", ["friendly_name": "Coffee machine Power"]),
                ("lock.front_door", "locked", ["friendly_name": "Front door"]),
                ("binary_sensor.smoke", "off", ["friendly_name": "Smoke", "device_class": "smoke"]),
                ("cover.bedroom_blinds", "closed", [
                    "friendly_name": "Bedroom blinds", "device_class": "blind", "current_position": 0,
                ]),
                ("light.bedside", "unavailable", ["friendly_name": "Bedside lamp"]),
            ]
        case .flat:
            [
                ("light.studio", "on", ["friendly_name": "Studio light"]),
                ("sensor.studio_temperature", "22", [
                    "friendly_name": "Studio temperature", "device_class": "temperature",
                    "unit_of_measurement": "°C",
                ]),
                ("switch.kettle", "off", ["friendly_name": "Kettle"]),
            ]
        }
        let changed = Date(timeIntervalSince1970: 1_780_000_000)
        return values.compactMap { entityId, state, attributes in
            try? HAEntity(
                entityId: entityId,
                state: state,
                lastChanged: changed,
                lastUpdated: changed,
                attributes: attributes,
                context: .init(id: entityId, userId: nil, parentId: nil)
            )
        }
    }

    /// The server's answers, read as the runtime keeps them.
    var data: DashboardServerData {
        var data = DashboardServerData()
        data.applyServer(server)
        data.applyRegistries(registries)
        return data
    }
}
