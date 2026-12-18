import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// What the history and logbook pages show, and over which stretch of time.
struct HistoryTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam") ?? .current
        calendar.firstWeekday = 2
        return calendar
    }

    /// 2026-12-18 10:25:00 in Amsterdam.
    private let now = Date(timeIntervalSince1970: 1_797_585_900)

    @Test func theAddressNamesTheEntitiesAndTheStretch() {
        let address = HistoryPageAddress(
            address: "/history?entity_id=sensor.a,light.b&start_date=2026-12-17T09:25:00.000Z&end_date=2026-12-18T09:25:00Z"
        )
        #expect(address == HistoryPageAddress(
            entityIds: ["sensor.a", "light.b"],
            start: Date(timeIntervalSince1970: 1_797_499_500),
            end: Date(timeIntervalSince1970: 1_797_585_900)
        ))
    }

    @Test func anAddressIsWrittenAsTheFrontendWritesIt() {
        let address = HistoryPageAddress(
            entityIds: ["sensor.a", "light.b"],
            start: Date(timeIntervalSince1970: 1_797_499_500)
        )
        #expect(
            address.address(panel: .history)
                == "/history?entity_id=sensor.a,light.b&start_date=2026-12-17T09:25:00.000Z"
        )
        #expect(HistoryPageAddress(address: address.address(panel: .logbook)) == address)
        #expect(HistoryPageAddress().address(panel: .logbook) == "/logbook")
    }

    @Test func thePanelsAreServedUnderTheFrontendsAddresses() {
        #expect(HistoryPanel.allCases.map(\.rawValue) == ["history", "logbook"])
    }

    @Test func anAddressWithoutAQueryAsksForNothing() {
        #expect(HistoryPageAddress(address: "/history") == HistoryPageAddress())
        #expect(HistoryPageAddress(address: nil) == HistoryPageAddress())
        #expect(HistoryPageAddress(address: "/logbook?entity_id=&start_date=soon") == HistoryPageAddress())
    }

    @Test func withoutAStretchThePageShowsThreeHoursAroundNow() {
        let interval = HistoryPageAddress().interval(now: now, calendar: calendar)
        // 09:00 to 12:00 in Amsterdam.
        #expect(interval == DateInterval(
            start: Date(timeIntervalSince1970: 1_797_580_800),
            end: Date(timeIntervalSince1970: 1_797_591_600)
        ))
    }

    @Test func aStretchWithOnlyAStartRunsToNow() {
        let start = now.addingTimeInterval(-3600)
        #expect(
            HistoryPageAddress(start: start).interval(now: now, calendar: calendar)
                == DateInterval(start: start, end: now)
        )
    }

    @Test func rangesAreCountedInTheHomesTimeZone() {
        let midnight = Date(timeIntervalSince1970: 1_797_548_400)
        #expect(
            HistoryRange.today.interval(now: now, calendar: calendar)
                == DateInterval(start: midnight, end: midnight.addingTimeInterval(24 * 3600))
        )
        #expect(
            HistoryRange.yesterday.interval(now: now, calendar: calendar)
                == DateInterval(start: midnight.addingTimeInterval(-24 * 3600), end: midnight)
        )
        #expect(
            HistoryRange.lastHour.interval(now: now, calendar: calendar)
                == DateInterval(start: now.addingTimeInterval(-3600), end: now)
        )
        // The week starts on the Monday, the 14th.
        #expect(
            HistoryRange.thisWeek.interval(now: now, calendar: calendar).start
                == midnight.addingTimeInterval(-4 * 24 * 3600)
        )
        #expect(HistoryRange.last7Days.interval(now: now, calendar: calendar).duration == 7 * 24 * 3600)
    }

    @Test func numbersShareALineChartWithTheOthersInTheirUnit() throws {
        let entities = try [
            #require(Fixtures.entity("sensor.living", "21", ["unit_of_measurement": "°C"])),
            #require(Fixtures.entity("light.kitchen", "on", [:])),
            #require(Fixtures.entity("sensor.power", "120", ["unit_of_measurement": "W"])),
            #require(Fixtures.entity("sensor.bedroom", "19", ["unit_of_measurement": "°C"])),
        ]
        let groups = HistoryChartGroups(
            entityIds: ["sensor.living", "light.kitchen", "sensor.gone", "sensor.power", "sensor.bedroom"]
        ) { entityId in entities.first { $0.entityId == entityId } }
        #expect(groups == HistoryChartGroups(
            lines: [
                .init(unit: "°C", entityIds: ["sensor.living", "sensor.bedroom"]),
                .init(unit: "W", entityIds: ["sensor.power"]),
            ],
            timeline: ["light.kitchen", "sensor.gone"]
        ))
    }
}
