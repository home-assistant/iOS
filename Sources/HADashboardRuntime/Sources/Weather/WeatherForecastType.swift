/// A kind of forecast a weather entity can give, in the order the frontend offers them
/// (`getSupportedForecastTypes`): the first one an entity supports is the one shown.
public enum WeatherForecastType: String, CaseIterable {
    case daily
    case twiceDaily = "twice_daily"
    case hourly

    /// The bit of `WeatherEntityFeature` that says an entity gives this forecast.
    public var feature: Int {
        switch self {
        case .daily: 1
        case .hourly: 2
        case .twiceDaily: 4
        }
    }

    /// The forecasts an entity whose `supported_features` is `features` gives.
    public static func supported(by features: Int) -> [WeatherForecastType] {
        allCases.filter { features & $0.feature != 0 }
    }
}
