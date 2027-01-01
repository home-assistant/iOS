#if os(tvOS)
import HAKit
import SwiftUI

/// The `todo-list` card: its items, each a stop that selecting ticks off, and one more to add an item.
struct TVTodoListCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var items: [TodoItem]?
    @State private var isAdding = false
    @State private var newItem = ""

    private let card: HADashboardTodoListCard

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
        } else {
            TVMessageCardView(title: entityId, message: context.strings.entityNotFound)
        }
    }

    private func content(_ list: HAEntity) -> some View {
        let strings = context.strings.todoList
        let features = TodoLists.features(of: list)
        let isUnavailable = Domain.State.unreadable.contains { $0.rawValue == list.state }
        let canUpdate = TodoListFeature.updateItem.isSupported(by: features) && !isUnavailable
        let now = Date()
        let sections = TodoListCardSections(
            items: items ?? [],
            order: card.displayOrder,
            dueWithin: card.dueDatePeriod,
            now: now,
            calendar: calendar
        )
        return VStack(alignment: .leading, spacing: 4) {
            if let title = card.title, !title.isEmpty {
                TVCardText(text: title)
                    .font(.system(size: 31, weight: .semibold))
                    .padding(.bottom, 12)
            }
            // Once the items are in: nothing is said while they load.
            if items != nil, sections.unchecked.isEmpty, sections.noStatus.isEmpty {
                TVCardText(text: strings.noUncheckedItems, isSecondary: true)
                    .font(.system(size: 27))
                    .padding(.vertical, 12)
            }
            ForEach(sections.unchecked + sections.noStatus) { item in
                row(item, canUpdate: canUpdate, now: now)
            }
            if card.hidesCreate != true, TodoListFeature.createItem.isSupported(by: features), !isUnavailable {
                TVListRow(icon: .plusIcon, iconColor: theme.color(.primary), title: strings.addItem) {
                    newItem = ""
                    isAdding = true
                }
            }
            if card.hidesCompleted != true, !sections.checked.isEmpty {
                if card.hidesSectionHeaders != true {
                    TVCardText(text: strings.checkedItems, isSecondary: true)
                        .font(.system(size: 25))
                        .padding(.top, 20)
                        .padding(.bottom, 6)
                }
                ForEach(sections.checked) { item in
                    row(item, canUpdate: canUpdate, now: now)
                }
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { TVCardBackground() }
        .focusSection()
        .alert(strings.addItem, isPresented: $isAdding) {
            TextField(strings.addItem, text: $newItem)
            Button(strings.addItem, action: add)
            Button(context.strings.cancel, role: .cancel) {}
        }
    }

    private func row(_ item: TodoItem, canUpdate: Bool, now: Date) -> some View {
        let isCompleted = item.status.isCompleted
        return TVListRow(
            icon: isCompleted ? .checkCircleIcon : .checkboxBlankCircleOutlineIcon,
            iconColor: isCompleted ? theme.color(.primary) : theme.color(.secondaryText),
            title: item.summary,
            subtitle: due(item, now: now),
            isSubtitleUrgent: !isCompleted && item.isOverdue(now: now, calendar: calendar),
            isDone: isCompleted
        ) {
            guard canUpdate else {
                return
            }
            context.changeTodoList(TodoActions.setCompleted(!isCompleted, uid: item.uid, entityId: entityId))
        }
    }

    /// "Today" for a day that is today, else how far it is ("in 2 days").
    private func due(_ item: TodoItem, now: Date) -> String? {
        guard let due = item.due, let deadline = TodoListCardSections.deadline(of: item, calendar: calendar) else {
            return nil
        }
        if case .date = due, calendar.isDate(deadline, inSameDayAs: now) {
            return context.strings.todoList.today
        }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = context.presenter.language
        return formatter.localizedString(for: deadline, relativeTo: now)
    }

    private func add() {
        let summary = newItem.trimmingCharacters(in: .whitespaces)
        guard !summary.isEmpty else {
            return
        }
        context.changeTodoList(TodoActions.add(summary: summary, entityId: entityId, calendar: calendar))
    }
}

#Preview {
    TVTodoListCardView(
        card: HADashboardTodoListCard(value: ["entity": "todo.shopping"]),
        entity: TVDashboardPreviewFixtures.context.states.observable(for: "todo.shopping")
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
