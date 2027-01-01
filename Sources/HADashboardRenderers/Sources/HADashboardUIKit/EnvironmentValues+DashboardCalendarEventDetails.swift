import SwiftUI

private struct DashboardCalendarEventDetailsKey: EnvironmentKey {
    static let defaultValue: ((CalendarEvent) -> AnyView)? = nil
}

public extension EnvironmentValues {
    /// The details of a calendar event, which a `calendar` card opens in a sheet when an event is
    /// tapped, as the calendar page does: the frontend's `dialog-calendar-event-detail`. The
    /// calendar page's, where the pages are shown (`dashboardPanelsEditors()` of
    /// `HADashboardPanelsKit`); with none, a tap on an event opens its calendar's details.
    var dashboardCalendarEventDetails: ((CalendarEvent) -> AnyView)? {
        get { self[DashboardCalendarEventDetailsKey.self] }
        set { self[DashboardCalendarEventDetailsKey.self] = newValue }
    }
}
