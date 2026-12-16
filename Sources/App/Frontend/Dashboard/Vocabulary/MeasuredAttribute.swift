import Foundation

/// The attributes of an entity whose value is a measure, and so is written with a unit the
/// attribute's meaning implies rather than as a bare number.
enum MeasuredAttribute: String, CaseIterable {
    /// 0 to 255 on the wire, and only meaningful while the light is on.
    case brightness
    case currentPosition = "current_position"
    case currentTiltPosition = "current_tilt_position"
    /// A fan's speed, which only means something while it is on.
    case percentage
    case currentHumidity = "current_humidity"
    case humidity
    case batteryLevel = "battery_level"
    case currentTemperature = "current_temperature"
    case temperature
    case targetTemperatureLow = "target_temp_low"
    case targetTemperatureHigh = "target_temp_high"
    case apparentTemperature = "apparent_temperature"

    /// What the value is a measure of.
    enum Unit {
        /// A share of 255, shown as a percentage.
        case brightness
        case percentage
        case temperature
    }

    var unit: Unit {
        switch self {
        case .brightness:
            return .brightness
        case .currentPosition, .currentTiltPosition, .percentage, .currentHumidity, .humidity, .batteryLevel:
            return .percentage
        case .currentTemperature, .temperature, .targetTemperatureLow, .targetTemperatureHigh, .apparentTemperature:
            return .temperature
        }
    }

    /// Whether the value only means something while the entity is on.
    var needsEntityOn: Bool {
        switch self {
        case .brightness, .percentage: return true
        default: return false
        }
    }
}
