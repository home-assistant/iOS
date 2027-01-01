#if os(tvOS)
import SwiftUI

/// Follows the events of a card's calendars over a stretch of time.
@MainActor
final class TVCalendarFeed: ObservableObject {
    @Published private var events: [String: [CalendarEvent]] = [:]

    /// Reads the events for as long as the task it runs in, and again as they change.
    func follow(
        _ entityIds: [String],
        over interval: DateInterval,
        calendar: Calendar,
        context: DashboardContext
    ) async {
        await withTaskGroup(of: Void.self) { group in
            for entityId in Set(entityIds) {
                group.addTask { @MainActor in
                    for await values in context.calendarEvents(entityId, interval.start, interval.end) {
                        self.events[entityId] = values.compactMap {
                            CalendarEvent(value: $0, entityId: entityId, calendar: calendar)
                        }
                    }
                }
            }
        }
    }

    /// What happens on a day, what lasts all of it first.
    func events(on day: Date, calendar: Calendar) -> [CalendarEvent] {
        Self.ordered(events.values.joined().filter { $0.happens(on: day, calendar: calendar) })
    }

    static func ordered(_ events: some Sequence<CalendarEvent>) -> [CalendarEvent] {
        events.sorted { lhs, rhs in
            if lhs.isAllDay != rhs.isAllDay {
                return lhs.isAllDay
            }
            return lhs.start == rhs.start ? lhs.id < rhs.id : lhs.start < rhs.start
        }
    }
}
#endif
