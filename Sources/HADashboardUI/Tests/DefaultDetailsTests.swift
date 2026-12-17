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
