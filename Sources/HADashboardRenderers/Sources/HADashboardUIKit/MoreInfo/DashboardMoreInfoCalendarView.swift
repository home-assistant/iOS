import HAKit
import SwiftUI

/// The details of a calendar: its row, then what is on in the next seven days, with a link to the
/// calendar page. The app's side of the frontend's `more-info-calendar`, under the
/// `state-card-content` every entity without a new design has.
///
/// The events are followed as they change while the details are open, from today's start to a
/// week later, in the colour the calendar page gives the first of its calendars.
struct DashboardMoreInfoCalendarView: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var events: [CalendarEvent]?

    let entity: HAEntity
    let now: Date

    /// `const VIEWS = ["listWeek"]`: seven days.
    private static let days = 7

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        calendar.locale = context.presenter.language
        return calendar
    }

    var body: some View {
        let today = calendar.startOfDay(for: now)
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            DashboardMoreInfoStateView(entity: entity, now: now)
            HAMoreInfoCalendar(
                title: context.strings.calendarUpcomingEvents,
                showMoreTitle: context.strings.showMore,
                days: events.map { days(of: $0, from: today) },
                emptyText: context.strings.calendarNoUpcomingEvents,
                onShowMore: { context.perform(.navigate(path: "/calendar")) }
            )
        }
        .task(id: "\(entity.entityId)|\(today.timeIntervalSince1970)") {
            await follow(from: today)
        }
    }

    private func follow(from today: Date) async {
        guard let end = calendar.date(byAdding: .day, value: Self.days, to: today) else {
            return
        }
        let calendar = calendar
        let entityId = entity.entityId
        for await values in context.calendarEvents(entityId, today, end) {
            events = values.compactMap { CalendarEvent(value: $0, entityId: entityId, calendar: calendar) }
        }
        // A host that answers nothing still ends the spinner.
        if events == nil {
            events = []
        }
    }

    /// The days from today with something on them, each with its events: the all-day ones first,
    /// then by when they start.
    private func days(of events: [CalendarEvent], from today: Date) -> [HAMoreInfoCalendar.Day] {
        // `.ha-fc-dot` in `--color-1`: the colour of the dialog's only calendar.
        let color = FrontendColors(rawValue: "--color-1")?.color ?? .haPrimary
        return (0 ..< Self.days).compactMap { offset -> HAMoreInfoCalendar.Day? in
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else {
                return nil
            }
            let dayEvents = events
                .filter { $0.happens(on: day, calendar: calendar) }
                .sorted { lhs, rhs in
                    lhs.isAllDay != rhs.isAllDay ? lhs.isAllDay : lhs.start < rhs.start
                }
            guard !dayEvents.isEmpty else {
                return nil
            }
            return HAMoreInfoCalendar.Day(
                id: "\(offset)",
                title: title(of: day, offset: offset),
                events: dayEvents.map { event in
                    HAMoreInfoCalendar.Event(
                        id: event.id,
                        time: time(of: event, on: day),
                        title: event.summary,
                        color: color
                    )
                }
            )
        }
    }

    /// "Today", "Tomorrow", then the weekday and the date (`formatDateWeekdayDay`).
    private func title(of day: Date, offset: Int) -> String {
        switch offset {
        case 0: return context.strings.calendarToday
        case 1: return context.strings.calendarTomorrow
        default:
            var style = Date.FormatStyle(
                date: .omitted,
                time: .omitted,
                locale: context.presenter.language,
                calendar: calendar
            )
            .weekday(.wide)
            .day()
            .month(.wide)
            style.timeZone = calendar.timeZone
            return day.formatted(style)
        }
    }

    /// When an event starts, as `displayEventEnd: false` has it; "All day" for one with no time,
    /// or on the days after the first of one that runs on.
    private func time(of event: CalendarEvent, on day: Date) -> String {
        guard !event.isAllDay, calendar.isDate(event.start, inSameDayAs: day) else {
            return context.strings.calendarAllDay
        }
        var style = Date.FormatStyle(
            date: .omitted,
            time: .shortened,
            locale: context.presenter.language,
            calendar: calendar
        )
        style.timeZone = calendar.timeZone
        return event.start.formatted(style)
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("light.ceiling") {
        DashboardMoreInfoCalendarView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
