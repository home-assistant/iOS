import HADashboardUI
import SwiftUI

/// One to-do list's items (`hui-todo-list-card` in the to-do panel), drawn as the system lists
/// things: a field to add an item, the items still to do (dragged into order where the list
/// allows it, swiped away where items can go), then the completed ones with the button that
/// removes them. An item opens its editor.
struct DashboardTodoListView: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let entityId: String
    /// What the list allows (`supported_features`).
    let features: Int

    @State private var items: [TodoItem]?
    @State private var newItem = ""
    @State private var editing: TodoItem?
    @State private var isConfirmingClear = false
    @State private var error: String?
    @FocusState private var isAdding: Bool

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        return calendar
    }

    private func supports(_ feature: TodoListFeature) -> Bool {
        feature.isSupported(by: features)
    }

    var body: some View {
        Group {
            if let items {
                list(TodoLists.split(items))
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task(id: entityId) {
            for await values in context.todoItems(entityId) {
                items = values.compactMap(TodoItem.init(value:))
            }
        }
        .sheet(item: $editing) { item in
            DashboardTodoItemEditor(item: item, entityId: entityId, features: features, calendar: calendar)
                .environmentObject(context)
        }
        .alert(
            strings.errorLabel,
            isPresented: Binding(get: { error != nil }, set: {
                if !$0 {
                    error = nil
                }
            }),
            presenting: error
        ) { _ in
            Button(strings.okLabel, role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }

    private func list(_ split: (active: [TodoItem], completed: [TodoItem])) -> some View {
        List {
            if supports(.createItem) {
                Section {
                    HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                        Image(systemSymbol: .plusCircleFill)
                            .font(.title2)
                            .foregroundStyle(Color.haPrimary)
                        TextField(strings.todoAddItem, text: $newItem)
                            .focused($isAdding)
                            .submitLabel(.done)
                            .onSubmit(add)
                    }
                }
            }
            Section(strings.todoActive) {
                if split.active.isEmpty {
                    Text(strings.todoNoItems)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
                ForEach(split.active) { item in
                    row(item)
                }
                .onMove(perform: supports(.moveItem) ? { from, to in move(split.active, from: from, to: to) } : nil)
                .onDelete(perform: supports(.deleteItem) ? { remove(split.active, at: $0) } : nil)
            }
            if !split.completed.isEmpty {
                Section {
                    ForEach(split.completed) { item in
                        row(item)
                    }
                    .onDelete(perform: supports(.deleteItem) ? { remove(split.completed, at: $0) } : nil)
                } header: {
                    HStack {
                        Text(strings.todoCompleted)
                        Spacer(minLength: .zero)
                        if supports(.deleteItem) {
                            Button(strings.todoClearItems, role: .destructive) {
                                isConfirmingClear = true
                            }
                            .font(.subheadline)
                            .textCase(nil)
                            .confirmationDialog(
                                strings.todoClearConfirmTitle,
                                isPresented: $isConfirmingClear,
                                titleVisibility: .visible
                            ) {
                                Button(strings.todoClearItems, role: .destructive) {
                                    context.perform(.performAction(TodoActions.removeCompleted(entityId: entityId)))
                                }
                            } message: {
                                Text(strings.todoClearConfirmMessage)
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func row(_ item: TodoItem) -> some View {
        DashboardTodoItemRow(item: item, onToggle: supports(.updateItem) ? {
            context.perform(.performAction(TodoActions.setCompleted(
                !item.status.isCompleted,
                uid: item.uid,
                entityId: entityId
            )))
        } : nil)
            .contentShape(Rectangle())
            .onTapGesture {
                if supports(.updateItem) {
                    editing = item
                }
            }
    }

    // MARK: - Acting

    private func add() {
        let summary = newItem.trimmingCharacters(in: .whitespaces)
        guard !summary.isEmpty else {
            return
        }
        context.perform(.performAction(TodoActions.add(summary: summary, entityId: entityId, calendar: calendar)))
        newItem = ""
        // Ready for the next one, as a list being written goes.
        isAdding = true
    }

    private func remove(_ items: [TodoItem], at offsets: IndexSet) {
        let uids = offsets.map { items[$0].uid }
        context.perform(.performAction(TodoActions.remove(uids: uids, entityId: entityId)))
    }

    /// `moveItem`: the item goes after the one now before it, or to the top.
    private func move(_ active: [TodoItem], from source: IndexSet, to destination: Int) {
        guard let index = source.first else {
            return
        }
        var reordered = active
        reordered.move(fromOffsets: source, toOffset: destination)
        let moved = active[index]
        guard let newIndex = reordered.firstIndex(of: moved) else {
            return
        }
        let previous = newIndex > 0 ? reordered[newIndex - 1].uid : nil
        // Shown in its new place at once, and put back if the server refuses.
        let completed = TodoLists.split(items ?? []).completed
        items = reordered + completed
        Task {
            if let failure = await context.moveTodoItem(entityId, moved.uid, previous) {
                error = failure
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardTodoListView(entityId: "todo.shopping_list", features: 127)
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
