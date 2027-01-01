import HAKit
import SwiftUI

/// The details of the weather: the condition and the temperature now, a few readings and the
/// forecast. The app's side of the frontend's `more-info-weather`.
struct DashboardMoreInfoWeatherView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.calendar) private var calendar
    @State private var selectedType: String?
    @State private var streamed: [HADashboardValue]?

    let entity: HAEntity
    let now: Date

    var body: some View {
        let presenter = context.presenter
        let attributes = DashboardEntityAttributes(entity)
        let types = WeatherForecastType.supported(by: attributes.supportedFeatures)
        let type = selectedType.flatMap(WeatherForecastType.init(rawValue:)) ?? types.first
        // `getForecast`: what the server streams once it is more than a stub, else the forecast
        // an older integration keeps among its attributes.
        let entries = streamed.flatMap { $0.count > 2 ? $0 : nil }
            ?? (entity.attributes.dictionary["forecast"] as? [Any])?.map { HADashboardValue(any: $0) }
        let steps = entries?.compactMap(WeatherPresentation.Step.init)
        let readings = WeatherReadings(entity: entity, presenter: presenter)
        let degrees: (Double) -> String = { "\(presenter.number($0))°" }
        let label: (WeatherPresentation.Step) -> String = { step in
            switch type {
            case .hourly: presenter.timeText(step.date)
            case .twiceDaily: step.isDaytime == false ? context.strings.weatherNight : context.strings.weatherDay
            case .daily, nil: presenter.weekdayText(step.date)
            }
        }
        HAMoreInfoWeather(
            state: presenter.stateText(entity),
            condition: HAWeatherCondition(rawValue: entity.state),
            fallbackIcon: presenter.icon(entityId: entity.entityId, entity: entity),
            lastChanged: entity.lastChanged,
            now: now,
            temperature: readings.temperature(),
            temperatureUnit: readings.temperatureUnit,
            secondary: readings.summary(of: steps ?? [], now: now, calendar: calendar)?.text,
            readings: [
                attributes.number("pressure").map { _ in
                    .init(
                        id: "pressure",
                        icon: .gaugeIcon,
                        label: context.strings.weatherAirPressure,
                        value: presenter.attributeText("pressure", of: entity)
                    )
                },
                attributes.number("humidity").map { _ in
                    .init(
                        id: "humidity",
                        icon: .waterPercentIcon,
                        label: context.strings.weatherHumidity,
                        value: presenter.attributeText("humidity", of: entity)
                    )
                },
                attributes.number("wind_speed").map { _ in
                    .init(
                        id: "wind_speed",
                        icon: .weatherWindyIcon,
                        label: context.strings.weatherWindSpeed,
                        value: readings.wind
                    )
                },
                attributes.number("visibility").map { _ in
                    .init(
                        id: "visibility",
                        icon: .eyeIcon,
                        label: context.strings.weatherVisibility,
                        value: presenter.attributeText("visibility", of: entity)
                    )
                },
            ].compactMap { $0 },
            forecastTitle: types.isEmpty ? nil : "\(context.strings.weatherForecast):",
            forecastTabs: types.map { HATabItem(id: $0.rawValue, name: name(of: $0)) },
            forecastType: Binding(get: { type?.rawValue }, set: { selectedType = $0 }),
            forecast: steps.map { steps in
                WeatherPresentation.byDay(steps, calendar: calendar).enumerated().map { index, day in
                    HAMoreInfoWeather.ForecastDay(
                        id: String(index),
                        // A day's name over its steps, for a forecast with several a day.
                        header: type == .hourly || type == .twiceDaily
                            ? day.first.map { presenter.weekdayText($0.date) }
                            : nil,
                        items: day.enumerated().compactMap { offset, step in
                            guard step.temperature != nil || step.low != nil else { return nil }
                            return HAMoreInfoWeather.ForecastItem(
                                id: "\(index)-\(offset)",
                                label: label(step),
                                condition: step.condition.flatMap(HAWeatherCondition.init(rawValue:)),
                                isNight: step.isDaytime == false,
                                temperature: step.temperature.map(degrees) ?? "—",
                                low: step.low.map(degrees)
                            )
                        }
                    )
                }
            },
            attribution: attributes.string("attribution")
        )
        .task(id: type) {
            streamed = nil
            guard let type else { return }
            for await entries in context.forecasts(entity.entityId, type.rawValue) {
                streamed = entries
            }
        }
    }

    private func name(of type: WeatherForecastType) -> String {
        switch type {
        case .daily: context.strings.weatherDaily
        case .twiceDaily: context.strings.weatherTwiceDaily
        case .hourly: context.strings.weatherHourly
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("weather.home") {
        DashboardMoreInfoWeatherView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
