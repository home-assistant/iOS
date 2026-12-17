import Foundation

/// The attribute names the ported code reads or has a rule for. Any other attribute is displayed
/// through the general rules, so attribute names stay plain strings in the public methods.
public enum EntityAttributeName: String, CaseIterable, Hashable, Sendable {
    // Every entity
    case deviceClass = "device_class"
    case stateClass = "state_class"
    case supportedFeatures = "supported_features"
    case unitOfMeasurement = "unit_of_measurement"

    // Number entities
    case step

    // Temperatures, written with the server's temperature unit
    case temperature
    case currentTemperature = "current_temperature"
    case targetTemperature = "target_temperature"
    case targetTempTemp = "target_temp_temp"
    case targetTempHigh = "target_temp_high"
    case targetTempLow = "target_temp_low"
    case targetTempStep = "target_temp_step"
    case minTemp = "min_temp"
    case maxTemp = "max_temp"

    // Climate and humidifier
    case humidity
    case currentHumidity = "current_humidity"
    case targetHumidityLow = "target_humidity_low"
    case targetHumidityHigh = "target_humidity_high"
    case targetHumidityStep = "target_humidity_step"
    case minHumidity = "min_humidity"
    case maxHumidity = "max_humidity"

    // Cover and valve
    case currentPosition = "current_position"
    case currentTiltPosition = "current_tilt_position"

    // Fan
    case percentage

    // Light
    case brightness
    case colorTemp = "color_temp"
    case maxMireds = "max_mireds"
    case minMireds = "min_mireds"
    case colorTempKelvin = "color_temp_kelvin"
    case minColorTempKelvin = "min_color_temp_kelvin"
    case maxColorTempKelvin = "max_color_temp_kelvin"

    // Sun
    case azimuth
    case elevation
    case nextDawn = "next_dawn"
    case nextDusk = "next_dusk"
    case nextMidnight = "next_midnight"
    case nextNoon = "next_noon"
    case nextRising = "next_rising"
    case nextSetting = "next_setting"

    // Sensor
    case batteryLevel = "battery_level"

    // Media player
    case volumeLevel = "volume_level"
    case mediaDuration = "media_duration"

    // Input datetime
    case year
    case timestamp

    // Groups
    case entityId = "entity_id"
    case groupEntities = "group_entities"

    // Update
    case inProgress = "in_progress"
    case updatePercentage = "update_percentage"
    case displayPrecision = "display_precision"
    case latestVersion = "latest_version"
    case skippedVersion = "skipped_version"

    // Timer
    case remaining
    case finishesAt = "finishes_at"

    // Calendar
    case startTime = "start_time"
    case endTime = "end_time"

    // Automation and script
    case lastTriggered = "last_triggered"

    // Weather
    case visibility
    case precipitation
    case pressure
    case apparentTemperature = "apparent_temperature"
    case dewPoint = "dew_point"
    case templow
    case windGustSpeed = "wind_gust_speed"
    case windSpeed = "wind_speed"
    case cloudCoverage = "cloud_coverage"
    case precipitationProbability = "precipitation_probability"
    case visibilityUnit = "visibility_unit"
    case precipitationUnit = "precipitation_unit"
    case pressureUnit = "pressure_unit"
    case temperatureUnit = "temperature_unit"
    case windSpeedUnit = "wind_speed_unit"
}
