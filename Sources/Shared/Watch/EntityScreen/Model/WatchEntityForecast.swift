import Foundation

/// One hour of a weather forecast, as the server's `weather.get_forecasts` gives it.
public struct WatchEntityForecast: Equatable {
    public var date: Date
    public var condition: String
    public var temperature: Double

    public init(date: Date, condition: String, temperature: Double) {
        self.date = date
        self.condition = condition
        self.temperature = temperature
    }

    /// Reads the body the REST API answers `weather.get_forecasts` with when asked for the response:
    /// `{"service_response": {"<entity>": {"forecast": [...]}}}`. Empty when it is anything else.
    public static func forecasts(from data: Data, entityId: String) -> [WatchEntityForecast] {
        guard let body = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let response = body["service_response"] as? [String: Any],
              let entity = response[entityId] as? [String: Any],
              let items = entity["forecast"] as? [[String: Any]] else { return [] }
        return items.compactMap { item in
            guard let text = item["datetime"] as? String, let date = WatchEntityScreenBuilder.date(from: text),
                  let condition = item["condition"] as? String else { return nil }
            let temperature = (item["temperature"] as? Double) ?? (item["temperature"] as? Int).map(Double.init)
            return temperature.map { WatchEntityForecast(date: date, condition: condition, temperature: $0) }
        }
    }
}
