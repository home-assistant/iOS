#if os(tvOS)
import Foundation
@testable import HADashboardTVKit
import Testing

@MainActor
struct TVCalendarTests {
    private func calendar(firstWeekday: Int) throws -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Europe/Amsterdam"))
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    private func month(_ year: Int, _ month: Int, firstWeekday: Int = 2) throws -> (TVCalendarMonth, Calendar) {
        let calendar = try calendar(firstWeekday: firstWeekday)
        let date = try #require(calendar.date(from: DateComponents(year: year, month: month, day: 15)))
        return (TVCalendarMonth(containing: date, calendar: calendar), calendar)
    }

    @Test func aMonthIsDrawnInWholeWeeks() throws {
        let (december, calendar) = try month(2026, 12)
        // From Monday 30 November to Sunday 3 January.
        #expect(december.weeks.map(\.count) == [7, 7, 7, 7, 7])
        #expect(december.days.first.map { calendar.component(.day, from: $0) } == 30)
        #expect(december.days.last.map { calendar.component(.day, from: $0) } == 3)
        #expect(december.days.filter(december.contains).count == 31)
    }

    @Test func aWeekStartsWhereTheUsersDoes() throws {
        let (december, calendar) = try month(2026, 12, firstWeekday: 1)
        #expect(december.days.first.map { calendar.component(.weekday, from: $0) } == 1)
        #expect(december.days.first.map { calendar.component(.day, from: $0) } == 29)
    }

    @Test func aMonthOfFourWeeksHasNoOthers() throws {
        // February 2027 starts on a Monday.
        let (february, _) = try month(2027, 2)
        #expect(february.days.count == 28)
        #expect(february.days.allSatisfy { february.contains($0) })
    }

    /// The clocks change in March: a day is not always 24 hours.
    @Test func everyDayIsThereWhenTheClocksChange() throws {
        let (march, calendar) = try month(2026, 3)
        let numbers = march.days.filter(march.contains).map { calendar.component(.day, from: $0) }
        #expect(numbers == Array(1 ... 31))
    }

    @Test func whatLastsAllDayComesFirst() {
        let start = Date(timeIntervalSince1970: 1_780_000_000)
        func event(_ summary: String, _ hour: Double, isAllDay: Bool = false) -> CalendarEvent {
            CalendarEvent(
                entityId: "calendar.a",
                summary: summary,
                start: start.addingTimeInterval(hour * 3600),
                end: start.addingTimeInterval((hour + 1) * 3600),
                isAllDay: isAllDay
            )
        }
        let ordered = TVCalendarFeed.ordered([
            event("Late", 9),
            event("Early", 1),
            event("All day", 12, isAllDay: true),
        ])
        #expect(ordered.map(\.summary) == ["All day", "Early", "Late"])
    }
}
#endif
