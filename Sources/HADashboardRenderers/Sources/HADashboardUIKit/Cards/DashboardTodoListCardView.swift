import HAKit
import SwiftUI

/// The `todo-list` card: a to-do list's items to tick off, with a field to add one, in the groups
/// and the order the card asks for. The app's side of the frontend's `hui-todo-list-card`. A tap on
/// an item opens its editor, or ticks it off where the card says so; the completed items' menu
/// removes them all.
struct DashboardTodoListCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTodoItemEditor) private var editor
    @Environment(\.dashboardNow) private var fixedNow
    @ObservedObject private var entity: DashboardEntityObservable
    private let card: HADashboardTodoListCard

    @State private var items: [TodoItem]?
    @State private var newItem = ""
    @State private var editing: TodoItem?

    init(card: HADashboardTodoListCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    private var entityId: String {
        card.entity ?? ""
    }

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        return calendar
    }

    var body: some View {
        if let list = entity.entity {
            content(list)
                .task(id: entityId) {
                    for await values in context.todoItems(entityId) {
                        items = values.compactMap(TodoItem.init(value:))
                    }
                }
                .sheet(item: $editing) { item in
                    editor?(entityId, item)
                        .haSystemText()
                        .haLeavesPageBackground()
                        .environmentObject(context)
                }
        } else {
            HAMessageCard(header: entityId, message: context.strings.entityNotFound)
        }
    }

    private func content(_ list: HAEntity) -> some View {
        let strings = context.strings.todoList
        let features = TodoLists.features(of: list)
        let isUnavailable = Domain.State.unreadable.contains { $0.rawValue == list.state }
        let now = fixedNow ?? Date()
        let sections = TodoListCardSections(
            items: items ?? [],
            order: card.displayOrder,
            dueWithin: card.dueDatePeriod,
            now: now,
            calendar: calendar
        )
        let showsHeaders = card.hidesSectionHeaders != true
        let row: (TodoItem) -> HATodoListRow = { item in
            self.row(item, features: features, isUnavailable: isUnavailable, now: now)
        }
        var drawn: [HATodoListSection] = []
        if !sections.unchecked.isEmpty {
            drawn.append(HATodoListSection(
                id: "unchecked",
                title: showsHeaders ? strings.uncheckedItems : nil,
                rows: sections.unchecked.map(row)
            ))
        }
        if !sections.noStatus.isEmpty {
            // Always under its heading: without it, they would read as items still to do.
            drawn.append(HATodoListSection(
                id: "no-status",
                title: strings.noStatusItems,
                rows: sections.noStatus.map(row)
            ))
        }
        if card.hidesCompleted != true, !sections.checked.isEmpty {
            let canClear = TodoListFeature.deleteItem.isSupported(by: features)
            drawn.append(HATodoListSection(
                id: "checked",
                title: showsHeaders ? strings.checkedItems : nil,
                rows: sections.checked.map(row),
                actions: canClear && showsHeaders ? [HATodoListAction(
                    id: "clear",
                    title: strings.clearItems,
                    icon: .deleteSweepIcon,
                    isDestructive: true,
                    confirmation: HATodoListConfirmation(
                        title: strings.deleteConfirmTitle,
                        message: strings.deleteConfirmText(sections.checked.count),
                        confirmTitle: strings.delete,
                        cancelTitle: context.strings.cancel
                    )
                ) {
                    context.changeTodoList(TodoActions.remove(
                        uids: sections.checked.map(\.uid),
                        entityId: entityId
                    ))
                }] : []
            ))
        }
        return HATodoListCard(
            title: card.title,
            addField: card.hidesCreate != true && TodoListFeature.createItem.isSupported(by: features)
                ? HATodoListAddField(
                    placeholder: strings.addItem,
                    text: $newItem,
                    isDisabled: isUnavailable,
                    onAdd: add
                )
                : nil,
            sections: drawn,
            // Once the items are in: nothing is said while they load.
            emptyText: items != nil && sections.unchecked.isEmpty && sections.noStatus.isEmpty
                ? strings.noUncheckedItems
                : nil
        )
    }

    private func row(_ item: TodoItem, features: Int, isUnavailable: Bool, now: Date) -> HATodoListRow {
        let canUpdate = TodoListFeature.updateItem.isSupported(by: features) && !isUnavailable
        let canDelete = TodoListFeature.deleteItem.isSupported(by: features) && !isUnavailable
        let toggle: (() -> Void)? = canUpdate ? {
            context.changeTodoList(TodoActions.setCompleted(
                !item.status.isCompleted,
                uid: item.uid,
                entityId: entityId
            ))
        } : nil
        let deadline = TodoListCardSections.deadline(of: item, calendar: calendar)
        return HATodoListRow(
            id: item.uid,
            summary: item.summary,
            description: item.description,
            due: dueText(item, deadline: deadline, now: now),
            isOverdue: deadline.map { $0 < now } ?? false,
            isCompleted: item.status.isCompleted,
            onToggle: toggle,
            onTap: isUnavailable ? nil : card.itemTapAction == .toggle || editor == nil ? toggle : {
                editing = item
            },
            // A list that can remove items but not change them has a bin on each.
            onDelete: canDelete && !TodoListFeature.updateItem.isSupported(by: features) ? {
                context.changeTodoList(TodoActions.remove(uids: [item.uid], entityId: entityId))
            } : nil
        )
    }

    /// "Today" for a day that is today, else how far it is ("In 2 days", "3 hours ago").
    private func dueText(_ item: TodoItem, deadline: Date?, now: Date) -> String? {
        guard let due = item.due, let deadline else {
            return nil
        }
        if case .date = due, calendar.isDate(deadline, inSameDayAs: now) {
            return context.strings.todoList.today
        }
        return HARelativeTime.text(for: deadline, relativeTo: now, locale: context.presenter.language)
            .leadingCapitalized
    }

    private func add() {
        let summary = newItem.trimmingCharacters(in: .whitespaces)
        guard !summary.isEmpty else {
            return
        }
        context.changeTodoList(TodoActions.add(summary: summary, entityId: entityId, calendar: calendar))
        newItem = ""
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: todo-list\nentity: todo.shopping_list"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
