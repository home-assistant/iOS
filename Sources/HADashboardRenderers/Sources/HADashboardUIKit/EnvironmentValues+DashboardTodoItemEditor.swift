import SwiftUI

private struct DashboardTodoItemEditorKey: EnvironmentKey {
    static let defaultValue: ((_ entityId: String, _ item: TodoItem) -> AnyView)? = nil
}

public extension EnvironmentValues {
    /// The editor of an item of a to-do list, which a `todo-list` card opens in a sheet when an item
    /// is tapped: the frontend's `dialog-todo-item-editor`. The to-do page's, where the pages are
    /// shown (`dashboardPanelsEditors()` of `HADashboardPanelsKit`); with none, a tap on an item
    /// ticks it off.
    var dashboardTodoItemEditor: ((_ entityId: String, _ item: TodoItem) -> AnyView)? {
        get { self[DashboardTodoItemEditorKey.self] }
        set { self[DashboardTodoItemEditorKey.self] = newValue }
    }
}
