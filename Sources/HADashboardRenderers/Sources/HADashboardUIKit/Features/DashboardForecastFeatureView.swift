import SwiftUI

/// A small graph of a weather entity's forecast: the app's side of the frontend's
/// `hui-temperature-forecast-card-feature` (a bar from each day's low to its high, or a line of
/// the hours) and `hui-precipitation-forecast-card-feature` (how much or how likely rain is, per
/// day or hour).
///
/// It follows the forecast the feature asks for, or the first the entity gives.
struct DashboardForecastFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let feature: HADashboardCardFeature
    /// The forecast as the server last sent it, `nil` until it has.
    @State private var forecast: [HADashboardValue]?

    init(feature: HADashboardCardFeature, entity: DashboardEntityObservable) {
        self.feature = feature
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, ForecastFeature.supports(state),
           let type = ForecastFeature.resolution(of: state, configured: feature.forecastType) {
            let presenter = context.presenter
            let steps = ForecastFeature.steps(forecast ?? [])
            let now = Date()
            let showsLabels = feature.showsLabels != false
            let customColor = DashboardColor.color(named: feature.color)
            let unitSystem = presenter.wording.unitSystem
            let isTemperature = feature.kind == .temperatureForecast
            // What the graph draws, or `nil` when the forecast has nothing to draw.
            let graph: (chart: HAForecastChart, labels: HAForecastLabels)? = {
                if isTemperature {
                    let isFahrenheit = ForecastFeature.isFahrenheit(state, unitSystem: unitSystem)
                    if type == .hourly {
                        guard let line = ForecastFeature.hourlyTemperature(
                            steps,
                            current: DashboardEntityAttributes(state).number("temperature"),
                            now: now,
                            hours: feature.hoursToShow,
                            isFahrenheit: isFahrenheit
                        ), !line.points.isEmpty else {
                            return nil
                        }
                        return (
                            .line(
                                points: line.points.map { CGPoint(x: $0.x, y: $0.y) },
                                baseline: line.baseline,
                                colors: customColor == nil ? line.colors.map { Color(hex: $0) } : []
                            ),
                            .justified(ForecastFeature.hourLabels(
                                now: now,
                                hours: feature.hoursToShow,
                                locale: presenter.language,
                                timeZone: presenter.timeZone,
                                usesAmPm: presenter.usesAmPm
                            ))
                        )
                    }
                    let days = ForecastFeature.temperatureSteps(steps, type: type, days: feature.daysToShow)
                    guard !days.isEmpty else {
                        return nil
                    }
                    return (
                        .bars(
                            ForecastFeature.temperatureBars(days, isFahrenheit: isFahrenheit).map { bar in
                                HAForecastBar(
                                    slot: bar.slot,
                                    low: bar.low,
                                    high: bar.high,
                                    colors: customColor == nil ? bar.colors.map { Color(hex: $0) } : []
                                )
                            },
                            style: .range,
                            slots: days.count
                        ),
                        .even(ForecastFeature.dayLabels(
                            days,
                            type: type,
                            locale: presenter.language,
                            timeZone: presenter.timeZone
                        ))
                    )
                }
                let isImperial = ForecastFeature.isImperialPrecipitation(state, unitSystem: unitSystem)
                if type == .hourly {
                    let bars = ForecastFeature.hourlyPrecipitationBars(
                        steps,
                        kind: feature.precipitationType,
                        now: now,
                        hours: feature.hoursToShow,
                        isImperial: isImperial
                    )
                    guard !bars.isEmpty else {
                        return nil
                    }
                    let hours = Int(feature.hoursToShow ?? Double(ForecastFeature.defaultHoursToShow))
                    return (
                        .bars(
                            bars.map { HAForecastBar(slot: $0.slot, high: $0.high) },
                            style: .hourlyAmount,
                            slots: hours
                        ),
                        .slots(count: hours, labels: ForecastFeature.hourSlotLabels(
                            now: now,
                            hours: feature.hoursToShow,
                            locale: presenter.language,
                            timeZone: presenter.timeZone,
                            usesAmPm: presenter.usesAmPm
                        ))
                    )
                }
                let days = ForecastFeature.precipitationSteps(steps, type: type, days: feature.daysToShow)
                guard !days.isEmpty else {
                    return nil
                }
                return (
                    .bars(
                        ForecastFeature.precipitationBars(
                            days,
                            kind: feature.precipitationType,
                            type: type,
                            isImperial: isImperial
                        ).map { HAForecastBar(slot: $0.slot, high: $0.high) },
                        style: .amount,
                        slots: days.count
                    ),
                    .even(ForecastFeature.dayLabels(
                        days,
                        type: type,
                        locale: presenter.language,
                        timeZone: presenter.timeZone
                    ))
                )
            }()
            Group {
                if forecast == nil {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    HAForecastGraph(
                        chart: graph?.chart ?? .message(context.strings.forecastEmpty),
                        labels: showsLabels ? graph?.labels : nil,
                        // The tile's colour for a line without the palette's, and rain's own.
                        color: customColor
                            ?? (
                                isTemperature
                                    ? presenter.color(entity: state)
                                    : FrontendColors.stateWeatherRainyColor.color
                            ),
                        height: DashboardCardFeaturesView.height
                    )
                }
            }
            .frame(height: DashboardCardFeaturesView.height)
            .allowsHitTesting(false)
            .task(id: "\(entity.entityId)-\(type.rawValue)") {
                forecast = nil
                for await entries in context.forecasts(entity.entityId, type.rawValue) {
                    forecast = entries
                }
            }
        }
    }
}

#Preview {
    VStack {
        DashboardForecastFeatureView(
            feature: HADashboardCardFeature(type: "temperature-forecast"),
            entity: DashboardPreviewFixtures.context.states.observable(for: "weather.home")
        )
        DashboardForecastFeatureView(
            feature: HADashboardCardFeature(type: "precipitation-forecast"),
            entity: DashboardPreviewFixtures.context.states.observable(for: "weather.home")
        )
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
