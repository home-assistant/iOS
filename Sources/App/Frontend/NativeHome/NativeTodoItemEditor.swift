import HADashboardUI
import Shared
import SwiftUI

/// An item's editor (`dialog-todo-item-editor`), drawn as the system's forms are: its name, its
/// description and when it is due where the list keeps them, and Delete where items can go.
struct NativeTodoItemEditor: View {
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
        self._dueDate = State(initialValue: due ?? Date())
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
            Form {
                Section {
                    TextField(L10n.NativeHome.Todo.summary, text: $summary)
                    if TodoListFeature.setDescription.isSupported(by: features) {
                        TextField(L10n.NativeHome.Todo.description, text: $description, axis: .vertical)
                            .lineLimit(3 ... 8)
                    }
                }
                if canSetDue {
                    Section {
                        Toggle(L10n.NativeHome.Todo.due, isOn: $hasDue.animation())
                        if hasDue {
                            DatePicker(
                                L10n.NativeHome.Todo.due,
                                selection: $dueDate,
                                displayedComponents: hasTime ? [.date, .hourAndMinute] : [.date]
                            )
                            .environment(\.timeZone, calendar.timeZone)
                        }
                    }
                }
                if TodoListFeature.deleteItem.isSupported(by: features) {
                    Section {
                        Button(L10n.NativeHome.Todo.deleteItem, role: .destructive) {
                            isConfirmingDelete = true
                        }
                        .confirmationDialog(
                            L10n.NativeHome.Todo.deleteConfirm,
                            isPresented: $isConfirmingDelete,
                            titleVisibility: .visible
                        ) {
                            Button(L10n.NativeHome.Todo.deleteItem, role: .destructive) {
                                context.perform(.performAction(TodoActions.remove(
                                    uids: [item.uid],
                                    entityId: entityId
                                )))
                                dismiss()
                            }
                        }
                    }
                }
            }
            .navigationTitle(L10n.NativeHome.Todo.editItem)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.NativeHome.Todo.save) {
                        save()
                    }
                    .disabled(summary.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let due: TodoItemDue? = !hasDue ? nil : hasTime
            ? .dateTime(dueDate)
            : .date(calendar.dateComponents([.year, .month, .day], from: dueDate))
        context.perform(.performAction(TodoActions.update(
            uid: item.uid,
            summary: summary.trimmingCharacters(in: .whitespaces),
            description: description,
            due: due,
            features: features,
            entityId: entityId,
            calendar: calendar
        )))
        dismiss()
    }
}

#Preview {
    NativeTodoItemEditor(
        item: TodoItem(uid: "1", summary: "Milk", description: "Oat"),
        entityId: "todo.shopping_list",
        features: 127,
        calendar: .current
    )
    .environmentObject(DashboardPreviewFixtures.context)
}
