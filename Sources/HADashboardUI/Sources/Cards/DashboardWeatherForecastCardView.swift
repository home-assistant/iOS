import SwiftUI

/// The `weather-forecast` card: the weather now, over the next few days or hours.
struct DashboardWeatherForecastCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var forecast: [HADashboardValue] = []

    private let card: HADashboardWeatherForecastCard

    init(card: HADashboardWeatherForecastCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    /// The bits of `WeatherEntityFeature` that say which forecasts an entity has, in the order the
    /// frontend prefers them.
    private static let forecastTypes = [(1, "daily"), (2, "hourly"), (4, "twice_daily")]
    /// How many entries the frontend shows when the card does not say.
    private static let defaultForecastSlots = 5
    private static let conditionIcons: [String: MaterialDesignIcons] = [
        "clear-night": .weatherNightIcon,
        "cloudy": .weatherCloudyIcon,
        "fog": .weatherFogIcon,
        "hail": .weatherHailIcon,
        "lightning": .weatherLightningIcon,
        "lightning-rainy": .weatherLightningRainyIcon,
        "partlycloudy": .weatherPartlyCloudyIcon,
        "pouring": .weatherPouringIcon,
        "rainy": .weatherRainyIcon,
        "snowy": .weatherSnowyIcon,
        "snowy-rainy": .weatherSnowyRainyIcon,
        "sunny": .weatherSunnyIcon,
        "windy": .weatherWindyIcon,
        "windy-variant": .weatherWindyVariantIcon,
    ]

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        let temperature = (attributes["temperature"] as? NSNumber)?.doubleValue
        let unit = attributes["temperature_unit"] as? String ?? presenter.temperatureUnit
        let features = (attributes["supported_features"] as? NSNumber)?.intValue ?? 0
        let forecastType = card.showsForecast
            ? card.forecastType ?? Self.forecastTypes.first { features & $0.0 != 0 }?.1
            : nil
        let secondary = presenter.text(
            .parts([.attribute(card.secondaryInfoAttribute ?? "humidity")]),
            defaultParts: [],
            entityId: card.entity,
            entity: state
        )
        let degrees: (Double) -> String = { value in
            "\(DashboardEntityPresenter.format(card.roundsTemperature ? value.rounded() : value))°"
        }
        HAWeatherForecastCard(
            name: presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
                ?? presenter.name(entityId: card.entity, entity: state),
            icon: presenter.icon(entityId: card.entity, entity: state),
            temperature: temperature.map { value in
                "\(DashboardEntityPresenter.format(card.roundsTemperature ? value.rounded() : value)) \(unit)"
            } ?? "",
            condition: state.map { context.describer.stateName($0.state, $0.domain).leadingCapitalized },
            attributes: [secondary].compactMap { $0 },
            forecast: forecast.prefix(card.forecastSlots ?? Self.defaultForecastSlots).enumerated()
                .compactMap { index, entry in
                    guard let date = entry["datetime"]?.stringValue.flatMap(Self.date(from:)),
                          let high = entry["temperature"]?.doubleValue else {
                        return nil
                    }
                    return HAWeatherForecastEntry(
                        id: String(index),
                        label: forecastType == "hourly"
                            ? date.formatted(.dateTime.hour())
                            : date.formatted(.dateTime.weekday(.abbreviated)),
                        icon: Self.conditionIcons[entry["condition"]?.stringValue ?? ""] ?? .weatherCloudyIcon,
                        high: degrees(high),
                        low: entry["templow"]?.doubleValue.map(degrees)
                    )
                }
        )
        .contentShape(Rectangle())
        .onTapGesture {
            context.run(card.tapAction, entityId: card.entity, fallback: .moreInfo(entityId: nil))
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .task(id: forecastType) {
            guard let forecastType else {
                forecast = []
                return
            }
            for await entries in context.forecasts(card.entity, forecastType) {
                forecast = entries
            }
        }
    }

    /// A moment of a forecast, which the server writes with or without fractions of a second.
    private static func date(from text: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: text) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: text)
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: weather-forecast\nentity: weather.home"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
