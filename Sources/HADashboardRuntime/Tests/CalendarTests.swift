import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// The calendar page's events, calendars, repeat rules and the messages it sends.
@MainActor
struct CalendarTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam") ?? .current
        return calendar
    }

    private func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day)) ?? Date()
    }

    @Test func anEventIsReadInEitherFormTheServerSendsIt() {
        let timed = CalendarEvent(value: [
            "summary": "Dentist",
            "start": ["dateTime": "2026-12-18T09:00:00+01:00"],
            "end": ["dateTime": "2026-12-18T10:00:00+01:00"],
            "uid": "1",
            "location": "",
            "status": "tentative",
        ], entityId: "calendar.home", calendar: calendar)
        #expect(timed == CalendarEvent(
            entityId: "calendar.home",
            uid: "1",
            summary: "Dentist",
            start: Date(timeIntervalSince1970: 1_797_580_800),
            end: Date(timeIntervalSince1970: 1_797_584_400),
            status: .tentative
        ))

        let allDay = CalendarEvent(
            value: ["summary": "Holiday", "start": "2026-12-24", "end": "2026-12-27", "rrule": "FREQ=YEARLY"],
            entityId: "calendar.home",
            calendar: calendar
        )
        #expect(allDay?.isAllDay == true)
        #expect(allDay?.isRecurring == true)
        #expect(allDay?.start == day(2026, 12, 24))
        #expect(allDay?.happens(on: day(2026, 12, 26), calendar: calendar) == true)
        // The end is the day after the last one.
        #expect(allDay?.happens(on: day(2026, 12, 27), calendar: calendar) == false)
    }

    @Test func theCalendarsAreTheShownOnesByEntityIdEachWithItsColour() throws {
        let presenter = DashboardEntityPresenter(
            hass: HomeAssistantSnapshot(),
            strings: DashboardStrings(),
            describer: DashboardEntityDescriber()
        )
        let calendars = try CalendarSources.calendars(entities: [
            #require(Fixtures.entity("calendar.work", "off", ["friendly_name": "Work", "supported_features": 7])),
            #require(Fixtures.entity("calendar.home", "on", ["friendly_name": "Home"])),
            #require(Fixtures.entity("calendar.broken", "unavailable")),
        ], presenter: presenter)

        #expect(calendars == [
            CalendarSource(entityId: "calendar.home", name: "Home", colorIndex: 1),
            CalendarSource(entityId: "calendar.work", name: "Work", colorIndex: 2, features: 7),
        ])
        #expect(calendars[1].supports(.createEvent))
        #expect(!calendars[0].supports(.deleteEvent))
    }

    @Test func aRepeatIsItsFrequencyAndIntervalAndARicherRuleIsKept() {
        #expect(CalendarRepeat(rrule: "FREQ=WEEKLY;INTERVAL=2") == CalendarRepeat(frequency: .weekly, interval: 2))
        #expect(CalendarRepeat(frequency: .monthly).rrule == "FREQ=MONTHLY")
        #expect(CalendarRepeat(frequency: .daily, interval: 3).rrule == "FREQ=DAILY;INTERVAL=3")
        #expect(CalendarRepeat.isRicher("FREQ=WEEKLY;BYDAY=MO,WE"))
        #expect(!CalendarRepeat.isRicher("FREQ=WEEKLY;INTERVAL=2"))
        #expect(CalendarRepeat(rrule: "FREQ=HOURLY") == nil)
    }

    @Test func anAllDayEventIsSentUpToTheDayAfterItsLast() {
        let draft = CalendarEventDraft(
            summary: " Holiday ",
            isAllDay: true,
            start: day(2026, 12, 24),
            end: day(2026, 12, 26),
            rrule: "FREQ=YEARLY",
            location: "Home"
        )
        #expect(draft.event(calendar: calendar) == .object([
            "summary": .string("Holiday"),
            "dtstart": .string("2026-12-24"),
            "dtend": .string("2026-12-27"),
            "rrule": .string("FREQ=YEARLY"),
            "location": .string("Home"),
        ]))
        #expect(!CalendarEventDraft(start: day(2026, 12, 24), end: day(2026, 12, 24)).isValid)
    }

    @Test func aChangeToSomeOccurrencesSaysWhichOnes() {
        let delete = CalendarEventAction.delete(
            entityId: "calendar.home",
            uid: "1",
            recurrenceId: "20261224",
            range: .thisAndFuture
        )
        #expect(delete.data == .object([
            "entity_id": .string("calendar.home"),
            "uid": .string("1"),
            "recurrence_id": .string("20261224"),
            "recurrence_range": .string("THISANDFUTURE"),
        ]))
        #expect(CalendarRecurrenceRange.thisEvent.rawValue.isEmpty)
        #expect(CalendarEntityFeature.allCases.map(\.rawValue) == [1, 2, 4])
    }
}
