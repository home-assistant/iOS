import Foundation

/// A port of `getWeatherUnit` from the frontend's `src/data/weather.ts`.
public enum WeatherUnit {
    /// The unit of a weather entity's attribute: the one the entity says it uses, or else the one
    /// that follows from the server's unit system.
    ///
    /// - Parameters:
    ///   - config: The server's configuration.
    ///   - attributes: The attributes of the weather entity.
    ///   - measure: The attribute, such as `temperature` or `wind_speed`.
    public static func getWeatherUnit(
        _ config: ServerConfiguration,
        _ attributes: [String: Any],
        _ measure: String
    ) -> String {
        func attribute(_ name: EntityAttributeName) -> String? {
            StateDisplay.truthyString(attributes[name.rawValue])
        }
        let lengthUnit = config.unitSystem[.length] ?? ""
        let isMetric = lengthUnit == DisplayUnit.kilometers.rawValue
        switch EntityAttributeName(rawValue: measure) {
        case .visibility:
            return attribute(.visibilityUnit) ?? lengthUnit
        case .precipitation:
            return attribute(.precipitationUnit) ?? (isMetric ? DisplayUnit.millimeters : .inches).rawValue
        case .pressure:
            return attribute(.pressureUnit) ?? (isMetric ? DisplayUnit.hectopascals : .inchesOfMercury).rawValue
        case .apparentTemperature, .dewPoint, .temperature, .templow:
            return attribute(.temperatureUnit) ?? config.unitSystem[.temperature] ?? ""
        case .windGustSpeed, .windSpeed:
            return attribute(.windSpeedUnit) ?? "\(lengthUnit)/h"
        case .cloudCoverage, .humidity, .precipitationProbability:
            return DisplayUnit.percent.rawValue
        default:
            return config.unitSystem[measureNamed: measure] ?? ""
        }
    }
}
