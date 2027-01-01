import HAKit
import SwiftUI

/// The `weather-forecast` card: the weather now, over the next few days or hours.
struct DashboardWeatherForecastCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.calendar) private var calendar
    @Environment(\.dashboardNow) private var fixedNow
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var streamed: [HADashboardValue]?

    private let card: HADashboardWeatherForecastCard

    init(card: HADashboardWeatherForecastCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    private var now: Date { fixedNow ?? Date() }

    var body: some View {
        let requested = WeatherCardForecast.requestedType(card: card, entity: entity.entity)
        Group {
            if let state = entity.entity {
                if state.state == Domain.State.unavailable.rawValue {
                    unavailable(state)
                } else {
                    weather(state)
                }
            } else {
                HAMessageCard(header: card.entity, message: context.strings.entityNotFound)
            }
        }
        .task(id: requested) {
            streamed = nil
            guard let requested else { return }
            for await entries in context.forecasts(card.entity, requested.rawValue) {
                streamed = entries
            }
        }
    }

    private func weather(_ state: HAEntity) -> some View {
        let forecast = WeatherCardForecast(card: card, entity: state, streamed: streamed)
        return tappable(HAWeatherForecastCard(
            name: name(of: state),
            // Without a forecast, the weather now is all there is to show.
            current: card.showsCurrent || forecast.shown.isEmpty ? current(state, steps: forecast.steps) : nil,
            forecast: forecast.shown.enumerated().compactMap { index, step in
                entry(step, at: index, of: forecast)
            }
        ))
    }

    private func current(_ state: HAEntity, steps: [WeatherPresentation.Step]) -> HAWeatherForecastCard.Current {
        let presenter = context.presenter
        let readings = WeatherReadings(entity: state, presenter: presenter)
        let rounds = card.roundsTemperature
        let secondary = card.secondaryInfoAttribute.map {
            readings.reading(ofAttribute: $0, roundsTemperature: rounds)
        } ?? readings.summary(of: steps, now: now, calendar: calendar, roundsTemperature: rounds)
        let temperature = readings.temperature(rounded: rounds)
        return .init(
            condition: HAWeatherCondition(rawValue: state.state),
            icon: presenter.icon(entityId: card.entity, entity: state),
            state: presenter.stateText(state),
            temperature: temperature,
            unit: temperature == nil ? nil : readings.temperatureUnit,
            attributeIcon: secondary?.icon,
            attribute: secondary?.text
        )
    }

    private func entry(
        _ step: WeatherPresentation.Step,
        at index: Int,
        of forecast: WeatherCardForecast
    ) -> HAWeatherForecastEntry? {
        guard step.temperature != nil || step.low != nil else { return nil }
        let degrees: (Double) -> String = { value in
            "\(context.presenter.format(value, fractionDigits: card.roundsTemperature ? 0 : 3))°"
        }
        return HAWeatherForecastEntry(
            id: String(index),
            label: label(of: step, in: forecast),
            day: forecast.type == .twiceDaily ? day(of: step, after: index, in: forecast) : nil,
            condition: step.condition.flatMap(HAWeatherCondition.init(rawValue:)),
            isNight: step.isDaytime == false,
            high: step.temperature.map(degrees) ?? "—",
            // An hour has only one temperature.
            low: step.low.map(degrees) ?? (forecast.type == .hourly ? nil : "—")
        )
    }

    private func label(of step: WeatherPresentation.Step, in forecast: WeatherCardForecast) -> String {
        switch forecast.type {
        case .hourly: context.presenter.timeText(step.date)
        case .twiceDaily: step.isDaytime == false ? context.strings.weatherNight : context.strings.weatherDay
        case .daily, nil: context.presenter.weekdayText(step.date)
        }
    }

    /// The day a step falls on, for the first step of each.
    private func day(
        of step: WeatherPresentation.Step,
        after index: Int,
        in forecast: WeatherCardForecast
    ) -> HAWeatherForecastEntry.Day? {
        if index > 0, calendar.isDate(forecast.shown[index - 1].date, inSameDayAs: step.date) {
            return nil
        }
        return .init(context.presenter.weekdayText(step.date), isToday: calendar.isDate(step.date, inSameDayAs: now))
    }

    /// What the card says while the server has no weather to give.
    private func unavailable(_ state: HAEntity) -> some View {
        tappable(HACard {
            Text(verbatim: "\(name(of: state)) (\(card.entity)): \(context.presenter.stateText(state))")
                .haFont(.body)
                .haThemedText()
                .multilineTextAlignment(.center)
                .padding(DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, minHeight: Self.unavailableHeight)
        })
    }

    private static let unavailableHeight: CGFloat = 100

    private func name(of state: HAEntity) -> String {
        context.presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
            ?? context.presenter.name(entityId: card.entity, entity: state)
    }

    private func tappable(_ content: some View) -> some View {
        content
            .contentShape(Rectangle())
            .onTapGesture {
                context.run(
                    card.tapAction,
                    entityId: card.entity,
                    fallback: .moreInfo(entityId: nil),
                    doubleTap: card.doubleTapAction
                )
            }
            .haHoldAction(context.hold(card.holdAction, entityId: card.entity))
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: weather-forecast\nentity: weather.home"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
