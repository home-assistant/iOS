import Foundation
@testable import Shared
import Testing

/// The small values behind the watch's entity screens: levels, commands, histories, forecasts.
struct WatchEntityModelsTests {
    // MARK: - Level

    @Test func aLevelSnapsToItsStepsAndStaysInRange() {
        let level = WatchEntityLevel(kind: .number, value: 40, range: 0 ... 100, step: 5)
        #expect(level.value(atFill: 0.52) == 50)
        #expect(level.value(atFill: 2) == 100)
        #expect(level.value(atFill: -1) == 0)
        #expect(level.value(steppedBy: 2) == 50)
        #expect(level.value(steppedBy: -20) == 0)
        // A cover's fill grows as its position falls.
        let cover = WatchEntityLevel(kind: .coverPosition, value: 60, range: 0 ... 100, step: 1, isInverted: true)
        #expect(cover.value(atFill: 0.25) == 75)
        // Without a step every value in range is allowed.
        let free = WatchEntityLevel(kind: .number, value: 1, range: 0 ... 2, step: 0)
        #expect(free.value(atFill: 0.3) == 0.6)
        #expect(free.value(atFill: 5) == 2)
    }

    // MARK: - Command

    @Test func aCommandsDataIsWhatJSONTakes() throws {
        let command = WatchEntityCommand(domain: "alarm_control_panel", service: "alarm_disarm").adding("code", "1234")
        #expect(command.data == ["code": "1234"])
        let payload = WatchServiceCallSender.payload(entityId: "alarm_control_panel.home", data: command.payload)
        let body = try JSONSerialization.data(withJSONObject: payload)
        let decoded = try JSONSerialization.jsonObject(with: body) as? [String: String]
        #expect(decoded == ["code": "1234", "entity_id": "alarm_control_panel.home"])
    }

    @Test func aLightsColorsAreSentAsTheServerTakesThem() {
        let wheel = WatchEntityColors.command(hue: 0.5, saturation: 0.25)
        #expect(wheel.service == "turn_on")
        #expect(wheel.data == ["hs_color": [180.0, 25.0] as [AnyHashable]])
        #expect(wheel.expectedState == "on")
        let white = WatchEntityColors.command(kelvin: 3199.6)
        #expect(white.data == ["color_temp_kelvin": 3200])
        #expect(white.expectedAttributes["color_mode"] == AnyHashable("color_temp"))
    }

    @Test func aPickedDateIsSentInTheFormOfItsDomain() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
        let picked = Date(timeIntervalSince1970: 1_798_725_600)
        func command(_ domain: String, hasDate: Bool, hasTime: Bool) -> WatchEntityCommand {
            WatchEntityDateEdit(date: picked, hasDate: hasDate, hasTime: hasTime, domain: domain)
                .command(for: picked, calendar: calendar)
        }
        #expect(command("input_datetime", hasDate: true, hasTime: true).data == ["datetime": "2026-12-31 14:00:00"])
        #expect(command("input_datetime", hasDate: true, hasTime: false).data == ["date": "2026-12-31"])
        #expect(command("input_datetime", hasDate: false, hasTime: true).data == ["time": "14:00:00"])
        #expect(command("input_datetime", hasDate: true, hasTime: true).service == "set_datetime")
        #expect(command("date", hasDate: true, hasTime: false).data == ["date": "2026-12-31"])
        #expect(command("time", hasDate: false, hasTime: true).data == ["time": "14:00:00"])
        #expect(command("datetime", hasDate: true, hasTime: true).data == ["datetime": "2026-12-31T14:00:00Z"])
        #expect(command("datetime", hasDate: true, hasTime: true).service == "set_value")
    }

    @Test func aCodeIsTypedKeyByKey() {
        var entry = WatchEntityCodeEntry()
        #expect(entry.press(.submit) == nil)
        #expect(entry.press(.digit(1)) == nil)
        #expect(entry.press(.digit(2)) == nil)
        #expect(entry.press(.digit(3)) == nil)
        #expect(entry.press(.delete) == nil)
        #expect(entry.code == "12")
        #expect(entry.press(.submit) == "12")
        #expect(WatchEntityCodeEntry.keys.count == 12)
    }

    // MARK: - History

    private static let start = Date(timeIntervalSince1970: 1_798_639_200)
    private static let end = start.addingTimeInterval(WatchEntityHistory.span)

    private func history(_ entries: [(String, Double)]) -> WatchEntityHistory {
        WatchEntityHistory(
            entries: entries.map { .init(state: $0.0, date: Self.start.addingTimeInterval($0.1 * 3600)) },
            start: Self.start,
            end: Self.end
        )
    }

    @Test func aHistoryIsReadFromTheServersAnswer() throws {
        let body = """
        [[{"state": "20.5", "last_changed": "2026-12-30T14:00:00+00:00"},
          {"state": "21.0", "last_changed": "2026-12-30T20:00:00.123456+00:00"},
          {"state": "21.5"}]]
        """
        let history = try WatchEntityHistory(data: Data(body.utf8), start: Self.start, end: Self.end)
        #expect(history.entries.map(\.state) == ["20.5", "21.0"])
        #expect(history.entries.first?.date == Self.start)
        #expect(throws: (any Error).self) {
            try WatchEntityHistory(data: Data("{}".utf8), start: Self.start, end: Self.end)
        }
        let empty = try WatchEntityHistory(data: Data("[]".utf8), start: Self.start, end: Self.end)
        #expect(empty.entries.isEmpty)
        let query = WatchEntityHistory.queryItems(entityId: "sensor.a", end: Self.end)
        #expect(query.map(\.name) == ["filter_entity_id", "end_time", "minimal_response", "no_attributes"])
        #expect(query.first?.value == "sensor.a")
    }

    @Test func valuesAreSpreadOverTheDay() {
        let series = history([("10", 0), ("20", 0.5), ("unknown", 3), ("40", 12)]).series(slots: 24)
        #expect(series.count == 24)
        #expect(series[0] == 15)
        // An hour without a value keeps the one before it.
        #expect(series[5] == 15)
        #expect(series[12] == 40)
        #expect(series[23] == 40)
        #expect(history([("10", 0)]).series().isEmpty)
        #expect(history([("on", 0), ("off", 1)]).series().isEmpty)
        #expect(history([("1", 0), ("2", 1)]).series(slots: 0).isEmpty)
    }

    @Test func aCountersRiseIsCountedPerSlotAndAResetStartsAgain() {
        let increases = history([("100", 0), ("103", 6), ("2", 12), ("5", 18)]).increases(slots: 4)
        #expect(increases == [0, 3, 2, 3])
        #expect(history([]).increases().isEmpty)
    }

    @Test func periodsAreTheTimesAStateLasted() {
        let periods = history([("off", 0), ("on", 6), ("off", 12), ("on", 18)]).periods(in: ["on"])
        #expect(periods == [0.25 ... 0.5, 0.75 ... 1])
        // A state that began before the day is cut at its start.
        #expect(history([("on", -6), ("off", 6)]).periods(in: ["on"]) == [0 ... 0.25])
        let backwards = WatchEntityHistory(entries: [], start: Self.end, end: Self.start)
        #expect(backwards.periods(in: ["on"]).isEmpty)
    }

    // MARK: - Forecast and requests

    @Test func aForecastIsReadFromTheServersAnswer() {
        let body = """
        {"service_response": {"weather.home": {"forecast": [
          {"datetime": "2026-12-31T15:00:00+00:00", "condition": "cloudy", "temperature": 11.5},
          {"datetime": "2026-12-31T16:00:00+00:00", "condition": "rainy", "temperature": 10},
          {"datetime": "soon", "condition": "rainy", "temperature": 10},
          {"datetime": "2026-12-31T17:00:00+00:00", "condition": "rainy"}
        ]}}}
        """
        let forecast = WatchEntityForecast.forecasts(from: Data(body.utf8), entityId: "weather.home")
        #expect(forecast.map(\.temperature) == [11.5, 10])
        #expect(forecast.first?.condition == "cloudy")
        #expect(WatchEntityForecast.forecasts(from: Data(body.utf8), entityId: "weather.other").isEmpty)
        #expect(WatchEntityForecast.forecasts(from: Data("[]".utf8), entityId: "weather.home").isEmpty)
    }

    @Test func whatIsAskedOfTheServer() {
        let path = WatchEntityContentFetcher.historyPath(since: Self.start)
        #expect(path == ["api", "history", "period", "2026-12-30T14:00:00Z"])
        let body = WatchEntityContentFetcher.forecastBody(entityId: "weather.home") as? [String: String]
        #expect(body == ["entity_id": "weather.home", "type": "hourly"])
    }

    @Test func aScreenKnowsWhetherItsBottomIsTaken() {
        var screen = WatchEntityScreen(content: .fill(.init(value: "On")))
        #expect(!screen.hasBottomButtons)
        screen.center = .init(symbol: .system(.power), title: "Power", action: .refresh)
        #expect(screen.hasBottomButtons)
    }
}
