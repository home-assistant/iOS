import HADashboardUIKit
import SwiftUI

/// An item's editor opened from outside the to-do page, by a `todo-list` card: the page's own,
/// with what the item's list allows.
struct DashboardTodoItemEditorSheet: View {
    @EnvironmentObject private var context: DashboardContext
    let entityId: String
    let item: TodoItem

    var body: some View {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        return DashboardTodoItemEditor(
            item: item,
            entityId: entityId,
            features: TodoLists.features(of: context.states.entity(entityId)),
            calendar: calendar
        )
    }
}

#Preview {
    DashboardTodoItemEditorSheet(entityId: "todo.shopping_list", item: TodoItem(uid: "1", summary: "Milk"))
        .environmentObject(DashboardPreviewFixtures.context)
}
