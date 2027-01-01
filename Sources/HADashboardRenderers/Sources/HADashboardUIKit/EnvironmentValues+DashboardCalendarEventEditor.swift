import SwiftUI

private struct DashboardCalendarEventEditorKey: EnvironmentKey {
    static let defaultValue: ((_ day: Date) -> AnyView)? = nil
}

public extension EnvironmentValues {
    /// The editor of a new calendar event on a day, which a `calendar` card that shows Add event
    /// opens in a sheet: the frontend's `dialog-calendar-event-editor`. The calendar page's, where
    /// the pages are shown (`dashboardPanelsEditors()` of `HADashboardPanelsKit`); with none, the
    /// card has no Add event.
    var dashboardCalendarEventEditor: ((_ day: Date) -> AnyView)? {
        get { self[DashboardCalendarEventEditorKey.self] }
        set { self[DashboardCalendarEventEditorKey.self] = newValue }
    }
}
