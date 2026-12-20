import Foundation

/// What a weather entity's details say beside its state: ports of the helpers of the frontend's
/// `data/weather.ts` and `more-info-weather`.
public enum WeatherPresentation {
    /// One step of a forecast, read from what the server sends.
    public struct Step: Equatable {
        public let date: Date
        public let condition: String?
        public let temperature: Double?
        public let low: Double?
        public let precipitation: Double?
        /// How likely precipitation is, in percent.
        public let precipitationProbability: Double?
        /// `nil` when the forecast does not say, which reads as day.
        public let isDaytime: Bool?

        public init?(_ value: HADashboardValue) {
            guard let date = value["datetime"]?.stringValue.flatMap(WeatherPresentation.date(from:)) else {
                return nil
            }
            self.date = date
            self.condition = value["condition"]?.stringValue
            self.temperature = value["temperature"]?.doubleValue
            self.low = value["templow"]?.doubleValue
            self.precipitation = value["precipitation"]?.doubleValue
            self.precipitationProbability = value["precipitation_probability"]?.doubleValue
            self.isDaytime = value["is_daytime"]?.boolValue
        }

        public init(
            date: Date,
            condition: String? = nil,
            temperature: Double? = nil,
            low: Double? = nil,
            precipitation: Double? = nil,
            isDaytime: Bool? = nil,
            precipitationProbability: Double? = nil
        ) {
            self.date = date
            self.condition = condition
            self.temperature = temperature
            self.low = low
            self.precipitation = precipitation
            self.isDaytime = isDaytime
            self.precipitationProbability = precipitationProbability
        }
    }

    /// A moment of a forecast, which the server writes with or without fractions of a second.
    public static func date(from text: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: text) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: text)
    }

    /// Today's highest and lowest temperature, from the steps of the forecast that are today:
    /// `getWeatherExtrema`. As in the frontend, a step belongs to today when its day of the month
    /// is today's, and the first step of another day ends the search.
    public static func extrema(of forecast: [Step], now: Date, calendar: Calendar) -> (high: Double?, low: Double?)? {
        let today = calendar.component(.day, from: now)
        var high: Double?
        var low: Double?
        for step in forecast {
            guard calendar.component(.day, from: step.date) == today else { break }
            guard let temperature = step.temperature else { continue }
            if high.map({ temperature > $0 }) ?? true {
                high = temperature
            }
            // A step without a low of its own counts with its temperature.
            let stepLow = step.low ?? temperature
            if low.map({ stepLow < $0 }) ?? true {
                low = stepLow
            }
        }
        return high == nil && low == nil ? nil : (high, low)
    }

    /// The steps of a forecast by the day they fall on, in order: `_groupForecastByDay`.
    public static func byDay(_ forecast: [Step], calendar: Calendar) -> [[Step]] {
        var days: [[Step]] = []
        var keys: [DateComponents] = []
        for step in forecast {
            let key = calendar.dateComponents([.year, .month, .day], from: step.date)
            if let index = keys.firstIndex(of: key) {
                days[index].append(step)
            } else {
                keys.append(key)
                days.append([step])
            }
        }
        return days
    }
}
