import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// The details of the domains without a design of their own: which sections they get, how their
/// dates and times are read and sent, and how a stretch of their history is coloured.
@MainActor
struct DefaultDetailsTests {
    private func entity(_ entityId: String, _ state: String = "on", _ attributes: [String: Any] = [:]) throws
        -> HAEntity {
        try #require(Fixtures.entity(entityId, state, attributes))
    }

    // MARK: - Sections

    @Test func aButtonHasHistoryAndActivity() throws {
        let button = try entity("button.push", "unknown")
        #expect(EntityHistoryRules.showsHistory(for: button))
        #expect(EntityHistoryRules.showsActivity(for: button))
    }

    @Test func aMeasurementHasHistoryButNoActivity() throws {
        let temperature = try entity("sensor.outside", "15.6", ["unit_of_measurement": "°C"])
        #expect(EntityHistoryRules.isNumeric(temperature))
        #expect(EntityHistoryRules.showsHistory(for: temperature))
        #expect(!EntityHistoryRules.showsActivity(for: temperature))
        // A number the user sets is a number too, and its changes are still listed.
        let volume = try entity("number.volume", "42")
        #expect(EntityHistoryRules.isNumeric(volume))
        #expect(EntityHistoryRules.showsActivity(for: volume))
    }

    @Test func aDomainWithItsOwnDetailsHasNeither() throws {
        for entityId in ["light.ceiling", "date.day", "scene.movie", "cover.blinds"] {
            let entity = try entity(entityId)
            #expect(!EntityHistoryRules.showsHistory(for: entity))
            #expect(!EntityHistoryRules.showsActivity(for: entity))
        }
    }

    @Test func aDomainWithItsOwnDetailsHasAHistoryScreen() throws {
        let light = try #require(Fixtures.entity("light.ceiling", "on"))
        #expect(EntityHistoryRules.hasOwnScreen(for: light))
        #expect(EntityHistoryRules.showsHistory(for: light, onOwnScreen: true))
        #expect(!EntityHistoryRules.showsHistory(for: light))
        // A sensor's history is under its row already, and a camera has none.
        let sensor = try #require(Fixtures.entity("sensor.outside", "15"))
        #expect(!EntityHistoryRules.hasOwnScreen(for: sensor))
        let camera = try #require(Fixtures.entity("camera.door", "idle"))
        #expect(!EntityHistoryRules.hasOwnScreen(for: camera))
    }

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
}
