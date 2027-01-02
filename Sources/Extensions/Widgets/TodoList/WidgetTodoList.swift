import AppIntents
import Intents
import Shared
import SwiftUI
import WidgetKit

@available(iOS 17, macOS 14, *)
struct WidgetTodoList: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: WidgetsKind.todoList.rawValue,
            provider: WidgetTodoListAppIntentTimelineProvider(),
            content: WidgetTodoListView.init(entry:)
        )
        .configurationDisplayName(L10n.Widgets.TodoList.title)
        .description(L10n.Widgets.TodoList.description)
        .supportedFamilies(supportedFamilies)
    }

    var supportedFamilies: [WidgetFamily] {
        [.systemSmall, .systemMedium, .systemLarge] + WidgetFamily.extraLarges
    }
}

@available(iOS 17, macOS 14, *)
#Preview(as: .systemMedium, widget: {
    WidgetTodoList()
}, timeline: {
    WidgetTodoListEntry(
        date: Date(),
        serverId: "server-id",
        listId: "todo.shopping",
        listTitle: "Shopping List",
        items: [
            TodoListItem(
                summary: "Milk",
                uid: "1",
                status: "needs_action",
                description: "",
                due: Date()
            ),
            TodoListItem(summary: "Bread", uid: "2", status: "needs_action", description: ""),
            TodoListItem(
                summary: "Eggs",
                uid: "3",
                status: "needs_action",
                description: "",
                due: Date()
            ),
        ],
        family: .systemMedium
    )
})

@available(iOS 17, macOS 14, *)
#Preview(as: .systemSmall, widget: {
    WidgetTodoList()
}, timeline: {
    WidgetTodoListEntry(
        date: Date(),
        serverId: "server-id",
        listId: "todo.shopping",
        listTitle: "Shopping List",
        items: [
            TodoListItem(
                summary: "Milk",
                uid: "1",
                status: "needs_action",
                description: "",
                due: Date()
            ),
            TodoListItem(summary: "Bread", uid: "2", status: "needs_action", description: ""),
            TodoListItem(
                summary: "Eggs",
                uid: "3",
                status: "needs_action",
                description: "",
                due: Date()
            ),
        ],
        family: .systemMedium
    )
})

@available(iOS 17, macOS 14, *)
#Preview(as: .systemLarge, widget: {
    WidgetTodoList()
}, timeline: {
    WidgetTodoListEntry(
        date: Date(),
        serverId: "server-id",
        listId: "todo.shopping",
        listTitle: "Shopping List",
        items: [
            TodoListItem(
                summary: "Milk",
                uid: "1",
                status: "needs_action",
                description: "",
                due: Date()
            ),
            TodoListItem(summary: "Bread", uid: "2", status: "needs_action", description: ""),
            TodoListItem(
                summary: "Eggs",
                uid: "3",
                status: "needs_action",
                description: "",
                due: Date()
            ),
        ],
        family: .systemMedium
    )
})
@available(iOS 17, macOS 14, *)
#Preview(as: .systemSmall, widget: {
    WidgetTodoList()
}, timeline: {
    WidgetTodoListEntry(
        date: Date(),
        serverId: "server-id",
        listId: "todo.shopping",
        listTitle: "Shopping List",
        items: [
            TodoListItem(
                summary: "Milk",
                uid: "1",
                status: "needs_action",
                description: ""
            ),
            TodoListItem(summary: "Bread", uid: "2", status: "needs_action", description: ""),
            TodoListItem(
                summary: "Eggs",
                uid: "3",
                status: "needs_action",
                description: ""
            ),
        ],
        family: .systemMedium
    )
})
