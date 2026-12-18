import Foundation
import HAEntityDisplay

/// Entities of every kind the formatter has a rule for, as a server would send them, for the
/// snapshot tests. The clock of `EntityDisplayFormatter.english()` reads 2026-12-16 12:00 UTC.
enum DisplayFixtures {
    /// The registry entries some of the entities have.
    static let registry: [String: EntityRegistryDisplayEntry] = [
        "sensor.power": EntityRegistryDisplayEntry(displayPrecision: 1),
        "select.speed": EntityRegistryDisplayEntry(translationKey: "speed", platform: "demo"),
    ]

    static let entities: [DisplayEntity] = [
        entity("sensor.outside_temperature", "15.6", [
            "unit_of_measurement": "°C", "device_class": "temperature", "state_class": "measurement",
        ]),
        entity("sensor.outside_humidity", "48.0", ["unit_of_measurement": "%", "device_class": "humidity"]),
        entity("sensor.pressure", "1013.00", ["unit_of_measurement": "hPa"]),
        entity("sensor.power", "1234.5678", ["unit_of_measurement": "W", "device_class": "power"]),
        entity("sensor.energy", "0.00", ["unit_of_measurement": "MWh", "state_class": "total"]),
        entity("sensor.outside_temperature_low", "-3.5", ["unit_of_measurement": "°C"]),
        entity("sensor.phone_battery", "5", ["unit_of_measurement": "%", "device_class": "battery"]),
        entity("sensor.last_boot", "2026-12-16T09:30:00+00:00", ["device_class": "timestamp"]),
        entity("sensor.mode", "eco"),
        entity("sensor.broken", "unavailable", ["unit_of_measurement": "W"]),
        entity("binary_sensor.hallway_motion", "on", ["device_class": "motion"]),
        entity("binary_sensor.hallway_motion_clear", "off", ["device_class": "motion"]),
        entity("light.kitchen", "on", ["brightness": 128]),
        entity("light.bedroom", "off"),
        entity("cover.garage", "open", ["current_position": 70]),
        entity("cover.blind", "closed", ["current_position": 0]),
        entity("climate.thermostat", "heat", ["current_temperature": 19.5, "temperature": 21]),
        entity("fan.ceiling", "on", ["percentage": 33]),
        entity("humidifier.bedroom", "on", ["current_humidity": 41, "humidity": 50]),
        entity("valve.garden", "open", ["current_position": 25]),
        entity("timer.pasta", "active", [
            "duration": "0:10:00", "remaining": "0:10:00", "finishes_at": "2026-12-16T12:04:30+00:00",
        ]),
        entity("timer.laundry", "idle", ["duration": "1:30:00"]),
        entity("update.core", "on", ["installed_version": "2026.12.0", "latest_version": "2026.12.1"]),
        entity("input_number.volume", "42.0", ["min": 0, "max": 100, "step": 1, "mode": "slider"]),
        entity("input_datetime.wake_up", "07:30:00", ["has_date": false, "has_time": true]),
        entity("input_datetime.trip", "2026-12-24", ["has_date": true, "has_time": false]),
        entity("button.restart", "2026-12-16T11:55:00+00:00"),
        entity("scene.movie_night", "2026-12-15T20:00:00+00:00"),
        entity("select.speed", "ridiculous_speed"),
        entity("weather.home", "sunny", ["temperature": 4, "humidity": 80]),
    ]

    private static func entity(
        _ entityId: String,
        _ state: String,
        _ attributes: [String: Any] = [:]
    ) -> DisplayEntity {
        DisplayEntity(entityId: entityId, state: state, attributes: attributes)
    }
}
