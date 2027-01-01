import HADashboardUIKit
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
    /// The moves on their way to the server, and the list as it was before the first of them.
    @State private var pendingMoves = 0
    @State private var itemsBeforeMoves: [TodoItem]?
    /// The list as the last move left it.
    @State private var movedItems: [TodoItem]?
    @State private var hasRefusedMove = false
    @State private var newItem = ""
    @State private var editing: TodoItem?
    @State private var isConfirmingClear = false
    @State private var error: String?
    @FocusState private var isAdding: Bool
    /// The add field's icon, as large as an item's tick so the field's text starts where theirs does.
    @ScaledMetric(relativeTo: .body) private var addIconSize = HATodoItemRow.checkboxSize

    /// An item's row, edge to edge: it pads itself vertically, and sits `--ha-row-item-padding-inline`
    /// from the card's sides like everything else on the page.
    private static let rowInsets = EdgeInsets(
        top: .zero,
        leading: HATodoItemRow.horizontalPadding,
        bottom: .zero,
        trailing: HATodoItemRow.horizontalPadding
    )
    /// A section's header, in line with the rows' ticks and trailing edge, `--ha-space-2` above its card.
    private static let headerInsets = EdgeInsets(
        top: DesignSystem.Spaces.two,
        leading: HATodoItemRow.horizontalPadding,
        bottom: DesignSystem.Spaces.one,
        trailing: HATodoItemRow.horizontalPadding
    )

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
        HAInsetList {
            if supports(.createItem) {
                Section {
                    HStack(spacing: HATodoItemRow.spacing) {
                        Image(systemSymbol: .plusCircleFill)
                            .resizable()
                            .scaledToFit()
                            .frame(width: addIconSize, height: addIconSize)
                            .foregroundStyle(Color.haPrimary)
                        TextField(strings.todoAddItem, text: $newItem)
                            .focused($isAdding)
                            .submitLabel(.done)
                            .onSubmit(add)
                    }
                    .padding(.vertical, DesignSystem.Spaces.oneAndHalf)
                    .listRowInsets(Self.rowInsets)
                }
            }
            Section {
                if split.active.isEmpty {
                    Text(strings.todoNoItems)
                        .haTextStyle(.secondary)
                        .padding(.vertical, DesignSystem.Spaces.oneAndHalf)
                        .listRowInsets(Self.rowInsets)
                }
                ForEach(split.active) { item in
                    row(item)
                }
                .onMove(perform: supports(.moveItem) ? { from, to in move(split.active, from: from, to: to) } : nil)
                .onDelete(perform: supports(.deleteItem) ? { remove(split.active, at: $0) } : nil)
            } header: {
                header(strings.todoActive)
            }
            if !split.completed.isEmpty {
                Section {
                    ForEach(split.completed) { item in
                        row(item)
                    }
                    .onDelete(perform: supports(.deleteItem) ? { remove(split.completed, at: $0) } : nil)
                } header: {
                    header(strings.todoCompleted) {
                        if supports(.deleteItem) {
                            Button(strings.todoClearItems, role: .destructive) {
                                isConfirmingClear = true
                            }
                            .buttonStyle(.haBorderless)
                            .confirmationDialog(
                                strings.todoClearConfirmTitle,
                                isPresented: $isConfirmingClear,
                                titleVisibility: .visible
                            ) {
                                Button(strings.todoClearItems, role: .destructive) {
                                    context.changeTodoList(TodoActions.removeCompleted(entityId: entityId))
                                }
                            } message: {
                                Text(strings.todoClearConfirmMessage)
                            }
                        }
                    }
                }
            }
        }
    }

    /// A section's title (`.header h2`: the text's size, medium weight, the primary colour), with what
    /// acts on the section at the other end.
    private func header(_ title: String, @ViewBuilder trailing: () -> some View = { EmptyView() }) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .fontWeight(.medium)
                .haTextStyle(.primary)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: DesignSystem.Spaces.two)
            trailing()
        }
        .haFont(.subheadline)
        .textCase(nil)
        .listRowInsets(Self.headerInsets)
    }

    private func row(_ item: TodoItem) -> some View {
        DashboardTodoItemRow(item: item, onToggle: supports(.updateItem) ? {
            context.changeTodoList(TodoActions.setCompleted(
                !item.status.isCompleted,
                uid: item.uid,
                entityId: entityId
            ))
        } : nil)
            .contentShape(Rectangle())
            .onTapGesture {
                if supports(.updateItem) {
                    editing = item
                }
            }
            .listRowInsets(Self.rowInsets)
    }

    // MARK: - Acting

    private func add() {
        let summary = newItem.trimmingCharacters(in: .whitespaces)
        guard !summary.isEmpty else {
            return
        }
        context.changeTodoList(TodoActions.add(summary: summary, entityId: entityId, calendar: calendar))
        newItem = ""
        // Ready for the next one, as a list being written goes.
        isAdding = true
    }

    private func remove(_ items: [TodoItem], at offsets: IndexSet) {
        let uids = offsets.map { items[$0].uid }
        context.changeTodoList(TodoActions.remove(uids: uids, entityId: entityId))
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
        if pendingMoves == 0 {
            itemsBeforeMoves = items
        }
        pendingMoves += 1
        movedItems = reordered + completed
        items = movedItems
        Task {
            let failure = await context.moveTodoItem(entityId, moved.uid, previous)
            pendingMoves -= 1
            if let failure {
                error = failure
                hasRefusedMove = true
            }
            guard pendingMoves == 0 else {
                return
            }
            // Back to what the server last said, unless it said something since: it does when it takes a move.
            if hasRefusedMove, items == movedItems {
                items = itemsBeforeMoves
            }
            hasRefusedMove = false
        }
    }
}

#Preview {
    NavigationStack {
        DashboardTodoListView(entityId: "todo.shopping_list", features: 127)
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
