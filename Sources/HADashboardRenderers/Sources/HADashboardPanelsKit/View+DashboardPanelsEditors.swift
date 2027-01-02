import HADashboardUIKit
import SwiftUI

public extension View {
    /// Lets the cards of the dashboards inside open what the pages open: a `todo-list` card an
    /// item's editor, a `calendar` card an event's details and a new event's editor. Put it where
    /// the dashboards are shown, with the dashboard's context and the pages' words around it.
    func dashboardPanelsEditors() -> some View {
        environment(\.dashboardTodoItemEditor) { entityId, item in
            AnyView(DashboardTodoItemEditorSheet(entityId: entityId, item: item))
        }
        .environment(\.dashboardCalendarEventDetails) { event in
            AnyView(DashboardCalendarEventSheet(event: event))
        }
        .environment(\.dashboardCalendarEventEditor) { day in
            AnyView(DashboardCalendarNewEventSheet(day: day))
        }
    }
}
