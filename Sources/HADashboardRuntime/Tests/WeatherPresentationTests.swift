import Foundation
@testable import HADashboardRuntime
import Testing

/// What a weather entity's details say, against the frontend's `data/weather.ts`.
struct WeatherPresentationTests {
    private static var utc: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }

    /// 2026-12-17 09:00 UTC.
    private static let now = Date(timeIntervalSince1970: 1_797_498_000)

    private func step(hours: Double, _ temperature: Double?, low: Double? = nil) -> WeatherPresentation.Step {
        WeatherPresentation.Step(date: Self.now.addingTimeInterval(hours * 3600), temperature: temperature, low: low)
    }

    @Test func forecastsAreOfferedInTheFrontendsOrder() {
        #expect(WeatherForecastType.supported(by: 1 | 2 | 4) == [.daily, .twiceDaily, .hourly])
        #expect(WeatherForecastType.supported(by: 2) == [.hourly])
        #expect(WeatherForecastType.supported(by: 0).isEmpty)
        #expect(WeatherForecastType.allCases.map(\.rawValue) == ["daily", "twice_daily", "hourly"])
    }

    @Test(arguments: [
        (0.0, CardinalDirection.n), (11.2, .n), (11.3, .nne), (45.0, .ne), (90.0, .e), (180.0, .s),
        (270.0, .w), (337.5, .nnw), (348.75, .n), (359.0, .n),
    ])
    func aBearingIsTheDirectionItIsNearestTo(bearing: Double, expected: CardinalDirection) {
        #expect(CardinalDirection(bearing: bearing) == expected)
    }

    @Test func thereAreSixteenDirections() {
        #expect(CardinalDirection.allCases.map(\.letters) == [
            "N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW",
        ])
        #expect(CardinalDirection(bearing: .nan) == nil)
    }

    @Test func todaysHighAndLowComeFromTodaysSteps() {
        let hourly = [step(hours: 0, 12), step(hours: 3, 19), step(hours: 6, 8), step(hours: 30, 30)]
        let extrema = WeatherPresentation.extrema(of: hourly, now: Self.now, calendar: Self.utc)
        #expect(extrema?.high == 19)
        #expect(extrema?.low == 8)
    }

    @Test func aDailyStepBringsItsOwnLow() {
        let daily = [step(hours: 0, 19, low: 8), step(hours: 24, 15, low: 9)]
        let extrema = WeatherPresentation.extrema(of: daily, now: Self.now, calendar: Self.utc)
        #expect(extrema?.high == 19)
        #expect(extrema?.low == 8)
    }

    @Test func aForecastThatStartsTomorrowHasNoExtrema() {
        let later = [step(hours: 24, 15, low: 9)]
        #expect(WeatherPresentation.extrema(of: later, now: Self.now, calendar: Self.utc) == nil)
        #expect(WeatherPresentation.extrema(of: [], now: Self.now, calendar: Self.utc) == nil)
    }

    @Test func stepsAreGroupedByTheirDay() {
        let steps = [step(hours: 0, 1), step(hours: 6, 2), step(hours: 20, 3), step(hours: 40, 4)]
        let days = WeatherPresentation.byDay(steps, calendar: Self.utc)
        #expect(days.map { $0.compactMap(\.temperature) } == [[1, 2], [3], [4]])
    }

    @Test func aStepIsReadFromWhatTheServerSends() throws {
        let value = HADashboardValue(any: [
            "datetime": "2026-12-17T12:00:00+00:00",
            "condition": "rainy",
            "temperature": 19,
            "templow": 8.5,
            "is_daytime": false,
        ] as [String: Any])
        let step = try #require(WeatherPresentation.Step(value))
        #expect(step.condition == "rainy")
        #expect(step.temperature == 19)
        #expect(step.low == 8.5)
        #expect(step.isDaytime == false)
        #expect(WeatherPresentation.Step(HADashboardValue(any: ["temperature": 3] as [String: Any])) == nil)
    }
}
