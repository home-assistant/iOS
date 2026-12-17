import Foundation

/// The measures of the server's unit system, the keys of `hass.config.unit_system`.
public enum UnitSystemMeasure: String, CaseIterable, Hashable, Sendable {
    case length
    case accumulatedPrecipitation = "accumulated_precipitation"
    case area
    case mass
    case pressure
    case temperature
    case volume
    case windSpeed = "wind_speed"
}
