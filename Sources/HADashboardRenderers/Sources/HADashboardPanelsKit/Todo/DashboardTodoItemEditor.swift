import HADashboardUIKit
import SwiftUI

/// An item's editor (`dialog-todo-item-editor`), drawn as the system's forms are: its name, its
/// description and when it is due where the list keeps them, and Delete where items can go.
struct DashboardTodoItemEditor: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    let item: TodoItem
    let entityId: String
    let features: Int

    @State private var summary: String
    @State private var description: String
    @State private var hasDue: Bool
    @State private var dueDate: Date
    @State private var isConfirmingDelete = false
    private let originalDueDate: Date

    init(item: TodoItem, entityId: String, features: Int, calendar: Calendar) {
        self.item = item
        self.entityId = entityId
        self.features = features
        self._summary = State(initialValue: item.summary)
        self._description = State(initialValue: item.description ?? "")
        self._hasDue = State(initialValue: item.due != nil)
        let due: Date? = switch item.due {
        case let .date(components): calendar.date(from: components)
        case let .dateTime(date): date
        case nil: nil
        }
        let dueDate = due ?? Date()
        self.originalDueDate = dueDate
        _dueDate = State(initialValue: dueDate)
    }

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        return calendar
    }

    private var canSetDue: Bool {
        TodoListFeature.setDueDate.isSupported(by: features) || TodoListFeature.setDueDatetime.isSupported(by: features)
    }

    private var hasTime: Bool {
        TodoListFeature.setDueDatetime.isSupported(by: features)
    }

    var body: some View {
        NavigationStack {
            HAInsetList {
                Section {
                    TextField(strings.todoSummary, text: $summary)
                    if TodoListFeature.setDescription.isSupported(by: features) {
                        TextField(strings.todoDescription, text: $description, axis: .vertical)
                            .lineLimit(3 ... 8)
                    }
                }
                if canSetDue {
                    Section {
                        Toggle(strings.todoDue, isOn: $hasDue.animation())
                        if hasDue {
                            DatePicker(
                                strings.todoDue,
                                selection: $dueDate,
                                displayedComponents: hasTime ? [.date, .hourAndMinute] : [.date]
                            )
                            .environment(\.timeZone, calendar.timeZone)
                        }
                    }
                }
                if TodoListFeature.deleteItem.isSupported(by: features) {
                    Section {
                        Button(strings.todoDeleteItem, role: .destructive) {
                            isConfirmingDelete = true
                        }
                        .confirmationDialog(
                            strings.todoDeleteConfirm,
                            isPresented: $isConfirmingDelete,
                            titleVisibility: .visible
                        ) {
                            Button(strings.todoDeleteItem, role: .destructive) {
                                context.changeTodoList(TodoActions.remove(
                                    uids: [item.uid],
                                    entityId: entityId
                                ))
                                dismiss()
                            }
                        }
                    }
                }
            }
            .navigationTitle(strings.todoEditItem)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(strings.todoSave) {
                        save()
                    }
                    .disabled(summary.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        // A day without a time stays one until it is changed: at midnight it would be due a day early.
        let keepsDay = if case .date = item.due { dueDate == originalDueDate } else { false }
        let due: TodoItemDue? = !hasDue ? nil : hasTime && !keepsDay
            ? .dateTime(dueDate)
            : .date(calendar.dateComponents([.year, .month, .day], from: dueDate))
        context.changeTodoList(TodoActions.update(
            uid: item.uid,
            summary: summary.trimmingCharacters(in: .whitespaces),
            description: description,
            due: due,
            features: features,
            entityId: entityId,
            calendar: calendar
        ))
        dismiss()
    }
}

#Preview {
    DashboardTodoItemEditor(
        item: TodoItem(uid: "1", summary: "Milk", description: "Oat"),
        entityId: "todo.shopping_list",
        features: 127,
        calendar: .current
    )
    .environmentObject(DashboardPreviewFixtures.context)
}
