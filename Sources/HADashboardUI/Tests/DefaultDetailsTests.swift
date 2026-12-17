import Foundation
@testable import HADashboardUI
import HAKit
import Testing

/// The details of the domains without a design of their own: which sections they get, how their
/// dates and times are read and sent, and how a stretch of their history is coloured.
@MainActor
struct DefaultDetailsTests {
    private func entity(_ entityId: String, _ state: String = "on", _ attributes: [String: Any] = [:]) throws
        -> HAEntity {
        try #require(DashboardPreviewFixtures.entity(entityId, state, attributes))
    }

    // MARK: - Sections

    @Test func domainsWithDetailsOfTheirOwnAreTheFrontends() {
        #expect(Set(Domain.allCases.filter(\.hasOwnDetails).map(\.rawValue)) == [
            "alarm_control_panel", "automation", "calendar", "camera", "climate", "configurator", "conversation",
            "counter", "cover", "date", "datetime", "fan", "group", "humidifier", "image", "input_boolean",
            "input_datetime", "lawn_mower", "light", "lock", "media_player", "person", "remote", "script", "scene",
            "siren", "sun", "switch", "time", "timer", "timer_list", "update", "vacuum", "valve", "water_heater",
            "weather",
        ])
        #expect(Domain.allCases.filter(\.hidesHistoryInDetails) == [.camera, .configurator])
        #expect(Set(Domain.allCases.filter(\.hasNumericState)) == [.counter, .inputNumber, .number])
    }

    @Test func aButtonHasHistoryAndActivity() throws {
        let button = try entity("button.push", "unknown")
        #expect(DashboardMoreInfoHistorySections.showsHistory(for: button))
        #expect(DashboardMoreInfoHistorySections.showsActivity(for: button))
    }

    @Test func aMeasurementHasHistoryButNoActivity() throws {
        let temperature = try entity("sensor.outside", "15.6", ["unit_of_measurement": "°C"])
        #expect(DashboardMoreInfoHistorySections.isNumeric(temperature))
        #expect(DashboardMoreInfoHistorySections.showsHistory(for: temperature))
        #expect(!DashboardMoreInfoHistorySections.showsActivity(for: temperature))
        // A number the user sets is a number too, and its changes are still listed.
        let volume = try entity("number.volume", "42")
        #expect(DashboardMoreInfoHistorySections.isNumeric(volume))
        #expect(DashboardMoreInfoHistorySections.showsActivity(for: volume))
    }

    @Test func aDomainWithItsOwnDetailsHasNeither() throws {
        for entityId in ["light.ceiling", "date.day", "scene.movie", "cover.blinds"] {
            let entity = try entity(entityId)
            #expect(!DashboardMoreInfoHistorySections.showsHistory(for: entity))
            #expect(!DashboardMoreInfoHistorySections.showsActivity(for: entity))
        }
    }

    // MARK: - Dates and times

    private static var utc: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }

    @Test func aTimeOfDayIsReadAndWritten() {
        #expect(TimeOfDay("13:05:09") == TimeOfDay(hour: 13, minute: 5, second: 9))
        #expect(TimeOfDay("07:30") == TimeOfDay(hour: 7, minute: 30))
        #expect(TimeOfDay("25:00:00") == nil)
        #expect(TimeOfDay("unknown") == nil)
        #expect(TimeOfDay(hour: 7, minute: 5).text == "07:05:00")
    }

    @Test(arguments: [(0, 12, HADayPeriod.am), (1, 1, .am), (11, 11, .am), (12, 12, .pm), (13, 1, .pm), (23, 11, .pm)])
    func aTimeOfDayGoesToATwelveHourClockAndBack(hour: Int, shown: Int, period: HADayPeriod) {
        let components = TimeOfDay(hour: hour, minute: 15).components(twelveHour: true)
        #expect(components.hours == shown)
        #expect(components.period == period)
        #expect(TimeOfDay(components, twelveHour: true) == TimeOfDay(hour: hour, minute: 15))
        #expect(
            TimeOfDay(TimeOfDay(hour: hour, minute: 15).components(twelveHour: false), twelveHour: false)
                .hour == hour
        )
    }

    @Test func aDateIsSetByItsDay() throws {
        var value = try #require(DateTimeEntityValue(
            domain: .date,
            state: "2020-01-01",
            attributes: [:],
            calendar: Self.utc
        ))
        #expect(value.hasDay)
        #expect(!value.hasTime)
        value.day = .init(year: 2026, month: 12, day: 17)
        let request = try #require(value.request(calendar: Self.utc))
        #expect(request.service == .setValue)
        #expect(request.data == ["date": "2026-12-17"])
    }

    @Test func aTimeIsSetByItsTime() throws {
        var value = try #require(DateTimeEntityValue(
            domain: .time,
            state: "12:00:00",
            attributes: [:],
            calendar: Self.utc
        ))
        value.time = TimeOfDay(hour: 18, minute: 45)
        let request = try #require(value.request(calendar: Self.utc))
        #expect(request.data == ["time": "18:45:00"])
    }

    @Test func aDateAndTimeIsSetAsAnInstant() throws {
        var value = try #require(DateTimeEntityValue(
            domain: .dateTime,
            state: "2020-01-01T13:00:00+00:00",
            attributes: [:],
            calendar: Self.utc
        ))
        #expect(value.day == .init(year: 2020, month: 1, day: 1))
        #expect(value.time == TimeOfDay(hour: 13, minute: 0))
        value.time = TimeOfDay(hour: 14, minute: 30)
        let request = try #require(value.request(calendar: Self.utc))
        #expect(request.data == ["datetime": "2020-01-01T14:30:00.000Z"])
    }

    @Test func aHelperIsSetByWhatItHolds() throws {
        var both = try #require(DateTimeEntityValue(
            domain: .inputDatetime,
            state: "2020-01-01 13:00:00",
            attributes: ["has_date": true, "has_time": true],
            calendar: Self.utc
        ))
        both.day = .init(year: 2021, month: 2, day: 3)
        let request = try #require(both.request(calendar: Self.utc))
        #expect(request.service == .setDatetime)
        #expect(request.data == ["date": "2021-02-03", "time": "13:00:00"])

        let timeOnly = try #require(DateTimeEntityValue(
            domain: .inputDatetime,
            state: "06:15:00",
            attributes: ["has_date": false, "has_time": true],
            calendar: Self.utc
        ))
        #expect(!timeOnly.hasDay)
        #expect(timeOnly.request(calendar: Self.utc)?.data == ["time": "06:15:00"])
    }

    @Test func anUnknownDateHoldsNothingAndSendsNothing() throws {
        let value = try #require(DateTimeEntityValue(
            domain: .date,
            state: "unknown",
            attributes: [:],
            calendar: Self.utc
        ))
        #expect(value.day == nil)
        #expect(value.request(calendar: Self.utc) == nil)
        #expect(DateTimeEntityValue(domain: .light, state: "on", attributes: [:], calendar: Self.utc) == nil)
    }

    // MARK: - History colours

    @Test func aStateNobodyKnowsIsGreyAndOneOutOfReachIsNothing() throws {
        let sensor = try entity("sensor.words", "hello")
        #expect(HistoryTimelineColor.variable(forState: "unknown", of: sensor) == .historyUnknownColor)
        #expect(HistoryTimelineColor.variable(forState: "unavailable", of: sensor) == .historyUnavailableColor)
    }

    @Test func anOptionTakesTheChartColourAtItsPlace() throws {
        let select = try entity("select.speed", "fast", ["options": ["slow", "fast", "ridiculous"]])
        #expect(HistoryTimelineColor.variable(forState: "slow", of: select) == .color1)
        #expect(HistoryTimelineColor.variable(forState: "ridiculous", of: select) == .color3)
        let satellite = try entity("assist_satellite.kitchen", "idle")
        #expect(HistoryTimelineColor.variable(forState: "listening", of: satellite) == .color2)
    }

    @Test func aThemedStateTakesTheThemesColour() throws {
        let door = try entity("binary_sensor.door", "on", ["device_class": "door"])
        #expect(HistoryTimelineColor.variable(forState: "on", of: door).rawValue.hasPrefix("--state-"))
        #expect(HistoryTimelineColor.variable(forState: "off", of: door) == .stateInactiveColor)
    }

    @Test func anyOtherWordsKeepTheColourTheyWereFirstGiven() throws {
        let text = try entity("text.note", "one")
        let first = HistoryTimelineColor.variable(forState: "words nobody else uses 1", of: text)
        let second = HistoryTimelineColor.variable(forState: "words nobody else uses 2", of: text)
        #expect(first != second)
        #expect(first.rawValue.hasPrefix("--color-"))
        #expect(HistoryTimelineColor.variable(forState: "words nobody else uses 1", of: text) == first)
    }
}
