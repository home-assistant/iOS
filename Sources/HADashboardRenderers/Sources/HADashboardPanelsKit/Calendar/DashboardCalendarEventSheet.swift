import HADashboardUIKit
import SwiftUI

/// An event's details opened from outside the calendar page, by a `calendar` card: the page's own
/// details, which turn into its editor on Edit.
struct DashboardCalendarEventSheet: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let event: CalendarEvent
    @State private var isEditing = false

    var body: some View {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        let sources = CalendarSources.calendars(entities: context.states.all, presenter: context.presenter)
        let source = sources.first { $0.entityId == event.entityId }
        return Group {
            if isEditing {
                DashboardCalendarEventEditor(
                    event: event,
                    day: event.start,
                    calendars: sources.filter { $0.supports(.createEvent) },
                    calendar: calendar
                )
            } else {
                DashboardCalendarEventDetail(
                    event: event,
                    source: source,
                    color: source.flatMap { FrontendColors(rawValue: "--color-\($0.colorIndex)")?.color } ?? .haPrimary,
                    time: CalendarEventTimeText.text(
                        of: event,
                        calendar: calendar,
                        locale: context.presenter.language,
                        allDay: strings.calendarAllDay
                    ),
                    onEdit: { isEditing = true }
                )
            }
        }
    }
}

#Preview {
    DashboardCalendarEventSheet(event: CalendarEvent(
        entityId: "calendar.home",
        uid: "1",
        summary: "Dentist",
        start: Date(),
        end: Date().addingTimeInterval(3600)
    ))
    .environmentObject(DashboardPreviewFixtures.context)
}
