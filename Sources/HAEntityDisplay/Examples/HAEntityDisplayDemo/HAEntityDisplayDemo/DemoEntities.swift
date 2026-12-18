import Foundation
import HAEntityDisplay

/// The entities the demo offers, one of each kind the formatter has a rule for.
enum DemoEntities {
    /// The registry entries some of them have: a display precision, and where a translation is.
    static let registry: [String: EntityRegistryDisplayEntry] = [
        "sensor.power": EntityRegistryDisplayEntry(displayPrecision: 1),
        "select.speed": EntityRegistryDisplayEntry(translationKey: "speed", platform: "demo"),
    ]

    /// Built when asked, so that times are relative to now.
    static var all: [DemoEntity] {
        let now = Date()
        func iso(_ offset: TimeInterval) -> String {
            ISO8601DateFormatter().string(from: now.addingTimeInterval(offset))
        }
        return [
            DemoEntity(
                entityId: "sensor.outside_temperature",
                state: "15.6",
                attributesJSON: #"{"unit_of_measurement": "°C", "device_class": "temperature"}"#
            ),
            DemoEntity(
                entityId: "sensor.power",
                state: "1234.5678",
                attributesJSON: #"{"unit_of_measurement": "W", "device_class": "power"}"#
            ),
            DemoEntity(
                entityId: "sensor.outside_humidity",
                state: "48.0",
                attributesJSON: #"{"unit_of_measurement": "%", "device_class": "humidity"}"#
            ),
            DemoEntity(
                entityId: "sensor.last_boot",
                state: iso(-2 * 3600),
                attributesJSON: #"{"device_class": "timestamp"}"#
            ),
            DemoEntity(
                entityId: "binary_sensor.hallway_motion",
                state: "on",
                attributesJSON: #"{"device_class": "motion"}"#
            ),
            DemoEntity(entityId: "light.kitchen", state: "on", attributesJSON: #"{"brightness": 128}"#),
            DemoEntity(entityId: "cover.garage", state: "open", attributesJSON: #"{"current_position": 70}"#),
            DemoEntity(
                entityId: "climate.thermostat",
                state: "heat",
                attributesJSON: #"{"current_temperature": 19.5, "temperature": 21, "hvac_action": "heating"}"#
            ),
            DemoEntity(entityId: "fan.ceiling", state: "on", attributesJSON: #"{"percentage": 33}"#),
            DemoEntity(
                entityId: "timer.pasta",
                state: "active",
                attributesJSON: #"{"duration": "0:10:00", "remaining": "0:10:00", "finishes_at": "\#(iso(300))"}"#
            ),
            DemoEntity(
                entityId: "update.core",
                state: "on",
                attributesJSON: #"{"installed_version": "2026.12.0", "latest_version": "2026.12.1"}"#
            ),
            DemoEntity(
                entityId: "input_datetime.wake_up",
                state: "07:30:00",
                attributesJSON: #"{"has_date": false, "has_time": true}"#
            ),
            DemoEntity(entityId: "button.restart", state: iso(-300), attributesJSON: "{}"),
            DemoEntity(entityId: "select.speed", state: "ridiculous_speed", attributesJSON: "{}"),
            DemoEntity(
                entityId: "sensor.broken",
                state: "unavailable",
                attributesJSON: #"{"unit_of_measurement": "W"}"#
            ),
        ]
    }

    /// The server's English translations for the states above, as `frontend/get_translations`
    /// returns them.
    static let translations: [String: String] = [
        "component.binary_sensor.entity_component.motion.state.on": "Detected",
        "component.binary_sensor.entity_component.motion.state.off": "Clear",
        "component.demo.entity.select.speed.state.ridiculous_speed": "Ridiculous speed",
        "component.cover.entity_component._.state.open": "Open",
        "component.cover.entity_component._.state.closed": "Closed",
        "component.climate.entity_component._.state.heat": "Heat",
        "component.climate.entity_component._.state.off": "Off",
        "component.climate.entity_component._.state_attributes.hvac_action.state.heating": "Heating",
        "component.climate.entity_component._.state_attributes.hvac_action.name": "Current action",
        "component.climate.entity_component._.state_attributes.current_temperature.name": "Current temperature",
        "component.fan.entity_component._.state.on": "On",
        "component.light.entity_component._.state.on": "On",
        "component.light.entity_component._.state.off": "Off",
        "component.timer.entity_component._.state.active": "Active",
        "component.timer.entity_component._.state.idle": "Idle",
        "component.update.entity_component._.state.on": "Update available",
        "component.update.entity_component._.state.off": "Up-to-date",
    ]
}
