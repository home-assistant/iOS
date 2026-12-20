import Foundation
import HAKit

/// What the `temperature-forecast` and `precipitation-forecast` features draw from a weather
/// entity's forecast: the frontend's `hui-temperature-forecast-card-feature`,
/// `hui-precipitation-forecast-card-feature` and the helpers they share in
/// `card-features/common/forecast.ts` and `graph-labels.ts`.
///
/// Where a bar or a point sits is given as a fraction of the graph, so that drawing it at any
/// size is the renderer's.
public enum ForecastFeature {
    /// How many days a daily forecast shows when the feature does not say.
    public static let defaultDaysToShow = 7
    /// How many hours an hourly forecast shows when the feature does not say.
    public static let defaultHoursToShow = 24

    private static let hour: TimeInterval = 3600

    // MARK: - The forecast

    /// Whether the entity can show a forecast feature: a weather entity that gives any forecast.
    public static func supports(_ entity: HAEntity) -> Bool {
        entity.domain == Domain.weather.rawValue
            && !WeatherForecastType.supported(by: DashboardEntityAttributes(entity).supportedFeatures).isEmpty
    }

    /// The forecast the feature follows: the one it asks for if the entity gives it, else the
    /// first the entity gives (`resolveForecastResolution`).
    public static func resolution(
        of entity: HAEntity,
        configured: HADashboardForecastResolution?
    ) -> WeatherForecastType? {
        let supported = WeatherForecastType.supported(by: DashboardEntityAttributes(entity).supportedFeatures)
        if let configured = configured.flatMap({ WeatherForecastType(rawValue: $0.rawValue) }),
           supported.contains(configured) {
            return configured
        }
        return supported.first
    }

    /// The steps of the forecast as the server sends it, in its order.
    public static func steps(_ forecast: [HADashboardValue]) -> [WeatherPresentation.Step] {
        forecast.compactMap(WeatherPresentation.Step.init)
    }

    /// How many steps of a forecast make a day.
    public static func stepsPerDay(_ type: WeatherForecastType) -> Int {
        type == .twiceDaily ? 2 : 1
    }

    /// Whether the entity's temperatures are in °F: its own unit, else the server's.
    public static func isFahrenheit(_ entity: HAEntity, unitSystem: [String: String]) -> Bool {
        (DashboardEntityAttributes(entity).string("temperature_unit") ?? unitSystem["temperature"]) == "°F"
    }

    /// Whether the entity's precipitation is in inches: its own unit, else the one that goes with
    /// the server's lengths (`getWeatherUnit`).
    public static func isImperialPrecipitation(_ entity: HAEntity, unitSystem: [String: String]) -> Bool {
        let unit = DashboardEntityAttributes(entity).string("precipitation_unit")
            ?? (unitSystem["length"] == "km" ? "mm" : "in")
        return unit == "in"
    }

    private static func celsius(_ temperature: Double, isFahrenheit: Bool) -> Double {
        isFahrenheit ? (temperature - 32) * 5 / 9 : temperature
    }

    // MARK: - Temperature

    /// The days of a daily or twice-daily temperature forecast the feature shows: those with a
    /// high and a low, as many as `days` makes.
    public static func temperatureSteps(
        _ steps: [WeatherPresentation.Step],
        type: WeatherForecastType,
        days: Double?
    ) -> [WeatherPresentation.Step] {
        let count = Int(days ?? Double(defaultDaysToShow)) * stepsPerDay(type)
        return Array(steps.filter { step in
            step.temperature?.isFinite == true && step.low?.isFinite == true
        }.prefix(max(count, 0)))
    }

    /// A bar from each step's low to its high, on a scale from the lowest low to the highest
    /// high, painted from the warmth of its high down to that of its low.
    ///
    /// - Parameter steps: what ``temperatureSteps(_:type:days:)`` kept.
    public static func temperatureBars(_ steps: [WeatherPresentation.Step], isFahrenheit: Bool) -> [ForecastBarValue] {
        let lows = steps.compactMap(\.low)
        let highs = steps.compactMap(\.temperature)
        guard var lowest = lows.min(), var highest = highs.max() else {
            return []
        }
        if lowest == highest {
            lowest -= 1
            highest += 1
        }
        return steps.enumerated().compactMap { index, step in
            guard let high = step.temperature, let low = step.low else {
                return nil
            }
            return ForecastBarValue(
                slot: index,
                low: (low - lowest) / (highest - lowest),
                high: (high - lowest) / (highest - lowest),
                colors: TemperaturePalette.relativeGradient(
                    low: celsius(low, isFahrenheit: isFahrenheit),
                    high: celsius(high, isFahrenheit: isFahrenheit),
                    count: 3
                )
            )
        }
    }

    /// The line of an hourly temperature forecast from now to `hours` ahead, starting at the
    /// temperature the entity has now, or `nil` when there is nothing to draw.
    public static func hourlyTemperature(
        _ steps: [WeatherPresentation.Step],
        current: Double?,
        now: Date,
        hours: Double?,
        isFahrenheit: Bool
    ) -> ForecastLine? {
        let start = now.timeIntervalSince1970
        let end = latestHour(from: now, hours: hours)
        var data: [(time: TimeInterval, value: Double)] = current.map { [(start, $0)] } ?? []
        for step in steps {
            guard let temperature = step.temperature, !temperature.isNaN else {
                continue
            }
            let time = step.date.timeIntervalSince1970
            if time > end {
                break
            }
            if time >= start {
                data.append((time, temperature))
            }
        }
        guard let first = data.first else {
            return nil
        }
        let dataMin = data.map(\.value).min() ?? first.value
        let dataMax = data.map(\.value).max() ?? first.value
        let range = nonZero(dataMax - dataMin, or: dataMin * 0.1)
        let limits = (min: dataMin - range * 0.1, max: dataMax + range * 0.1)

        // `calcPoints`: another tenth of margin, and a baseline at zero.
        var minY = limits.min
        var maxY = limits.max
        let rangeY = nonZero(maxY - minY, or: minY * 0.1)
        maxY += rangeY * 0.1
        minY -= rangeY * 0.1
        var baseline = 1.0
        if maxY < 0 {
            maxY = min(0, maxY)
            baseline = 0
        } else if minY < 0 {
            baseline = maxY / nonZero(maxY - minY, or: 1)
        } else {
            minY = max(0, minY)
        }
        let yRange = nonZero(maxY - minY, or: 1)
        let xRange = nonZero(end - start, or: 1)
        let points = data.map { time, value in
            ForecastLine.Point(x: (time - start) / xRange, y: 1 - (value - minY) / yRange)
        }

        // The colours span the range the line is drawn in, margins included.
        let padRange = nonZero(limits.max - limits.min, or: limits.min * 0.1)
        return ForecastLine(
            points: points,
            baseline: baseline,
            colors: TemperaturePalette.absoluteGradient(
                low: celsius(limits.min - padRange * 0.1, isFahrenheit: isFahrenheit),
                high: celsius(limits.max + padRange * 0.1, isFahrenheit: isFahrenheit)
            )
        )
    }

    // MARK: - Precipitation

    /// The steps of a daily or twice-daily precipitation forecast the feature shows.
    public static func precipitationSteps(
        _ steps: [WeatherPresentation.Step],
        type: WeatherForecastType,
        days: Double?
    ) -> [WeatherPresentation.Step] {
        Array(steps.prefix(max(Int(days ?? Double(defaultDaysToShow)) * stepsPerDay(type), 0)))
    }

    /// How much precipitation fills a bar at least, so that a drizzle does not: more than this
    /// still raises the scale (`_referenceMaxAmount`).
    public static func referenceAmount(_ type: WeatherForecastType, isImperial: Bool) -> Double {
        switch type {
        case .hourly: isImperial ? 0.1 : 2.5
        case .twiceDaily: isImperial ? 0.25 : 6
        case .daily: isImperial ? 0.4 : 10
        }
    }

    /// A bar of each step's precipitation, from the bottom of the graph. A step without any is a
    /// bar of no height, drawn as a dot.
    public static func precipitationBars(
        _ steps: [WeatherPresentation.Step],
        kind: HADashboardPrecipitationType?,
        type: WeatherForecastType,
        isImperial: Bool
    ) -> [ForecastBarValue] {
        bars(
            steps.enumerated().map { ($0.offset, value(of: $0.element, kind: kind)) },
            kind: kind,
            reference: referenceAmount(type, isImperial: isImperial)
        )
    }

    /// A bar of precipitation for each hour from the next whole hour to `hours` ahead, in the slot
    /// of its hour. Hours the forecast says nothing of have no bar.
    public static func hourlyPrecipitationBars(
        _ steps: [WeatherPresentation.Step],
        kind: HADashboardPrecipitationType?,
        now: Date,
        hours: Double?,
        isImperial: Bool
    ) -> [ForecastBarValue] {
        let start = firstHour(after: now)
        let end = start + hour * (hours ?? Double(defaultHoursToShow))
        let inRange = steps.compactMap { step -> (Int, Double?)? in
            let time = step.date.timeIntervalSince1970
            guard time >= start, time < end else {
                return nil
            }
            return (Int(((time - start) / hour).rounded(.down)), value(of: step, kind: kind))
        }
        return bars(inRange, kind: kind, reference: referenceAmount(.hourly, isImperial: isImperial))
    }

    private static func value(of step: WeatherPresentation.Step, kind: HADashboardPrecipitationType?) -> Double? {
        kind == .probability ? step.precipitationProbability : step.precipitation
    }

    private static func bars(
        _ values: [(slot: Int, value: Double?)],
        kind: HADashboardPrecipitationType?,
        reference: Double
    ) -> [ForecastBarValue] {
        var scale = kind == .probability ? 100 : reference
        if kind != .probability {
            scale = values.compactMap(\.value).filter(\.isFinite).reduce(scale, max)
        }
        return values.map { slot, value in
            guard let value, value.isFinite, value > 0, scale > 0 else {
                return ForecastBarValue(slot: slot, low: 0, high: 0)
            }
            return ForecastBarValue(slot: slot, low: 0, high: value / scale)
        }
    }

    // MARK: - Labels

    /// The letter of each day under a daily or twice-daily graph: one for every day's steps
    /// (`renderDayLabels`).
    public static func dayLabels(
        _ steps: [WeatherPresentation.Step],
        type: WeatherForecastType,
        locale: Locale,
        timeZone: TimeZone
    ) -> [String] {
        var style = Date.FormatStyle(locale: locale, timeZone: timeZone).weekday(.narrow)
        style.calendar.timeZone = timeZone
        return stride(from: 0, to: steps.count, by: stepsPerDay(type)).map { steps[$0].date.formatted(style) }
    }

    /// The hours spread along an hourly temperature graph: one every quarter of it, from now
    /// (`renderHourLabels`).
    public static func hourLabels(
        now: Date,
        hours: Double?,
        locale: Locale,
        timeZone: TimeZone,
        usesAmPm: Bool
    ) -> [String] {
        let hours = hours ?? Double(defaultHoursToShow)
        let end = latestHour(from: now, hours: hours)
        let step = max(1, (hours / 4).rounded())
        let formatter = hourFormatter(locale: locale, timeZone: timeZone, usesAmPm: usesAmPm)
        return stride(from: 0.0, through: hours, by: step)
            .map { now.addingTimeInterval($0 * hour) }
            .filter { $0.timeIntervalSince1970 <= end }
            .map(formatter.string(from:))
    }

    /// The hours under an hourly precipitation graph, by the slot of the hour they name: one in
    /// every quarter of the slots, from the next whole hour (`renderHourSlotLabels`).
    public static func hourSlotLabels(
        now: Date,
        hours: Double?,
        locale: Locale,
        timeZone: TimeZone,
        usesAmPm: Bool
    ) -> [Int: String] {
        let count = Int(hours ?? Double(defaultHoursToShow))
        let step = max(1, Int((Double(count) / 4).rounded()))
        let start = firstHour(after: now)
        let formatter = hourFormatter(locale: locale, timeZone: timeZone, usesAmPm: usesAmPm)
        return Dictionary(uniqueKeysWithValues: stride(from: 0, to: count, by: step).map { slot in
            (slot, formatter.string(from: Date(timeIntervalSince1970: start + Double(slot) * hour)))
        })
    }

    private static func hourFormatter(locale: Locale, timeZone: TimeZone, usesAmPm: Bool) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timeZone
        formatter.setLocalizedDateFormatFromTemplate(usesAmPm ? "ha" : "H")
        return formatter
    }

    // MARK: - Time

    /// The last whole hour `hours` from now.
    private static func latestHour(from now: Date, hours: Double?) -> TimeInterval {
        let ahead = now.timeIntervalSince1970 + (hours ?? Double(defaultHoursToShow)) * hour
        return (ahead / hour).rounded(.down) * hour
    }

    private static func firstHour(after now: Date) -> TimeInterval {
        (now.timeIntervalSince1970 / hour).rounded(.up) * hour
    }

    /// `value || fallback`, as the frontend writes a range that may be zero.
    private static func nonZero(_ value: Double, or fallback: Double) -> Double {
        value == 0 || value.isNaN ? fallback : value
    }
}
