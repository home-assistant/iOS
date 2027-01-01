import HADashboardUIKit
import SwiftUI

/// The editor of a new event opened from outside the calendar page, by a `calendar` card: the
/// page's own, on the calendars that take new events.
struct DashboardCalendarNewEventSheet: View {
    @EnvironmentObject private var context: DashboardContext
    let day: Date

    var body: some View {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        let sources = CalendarSources.calendars(entities: context.states.all, presenter: context.presenter)
        return DashboardCalendarEventEditor(
            event: nil,
            day: day,
            calendars: sources.filter { $0.supports(.createEvent) },
            calendar: calendar
        )
    }
}

#Preview {
    DashboardCalendarNewEventSheet(day: Date())
        .environmentObject(DashboardPreviewFixtures.context)
}
