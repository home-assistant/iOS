import HADashboardUI
import SwiftUI

/// An item of a to-do list, as Reminders lists one: a round tick to finish it, what it is, its
/// description and when it is due, in red once it is late.
struct DashboardTodoItemRow: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let item: TodoItem
    /// Ticks it off or back on; `nil` where the list cannot change its items.
    let onToggle: (() -> Void)?

    var body: some View {
        let presenter = context.presenter
        var calendar = Calendar.current
        calendar.timeZone = presenter.timeZone
        let isOverdue = item.isOverdue(now: Date(), calendar: calendar)
        return HStack(alignment: .top, spacing: DesignSystem.Spaces.oneAndHalf) {
            Button {
                onToggle?()
            } label: {
                Image(systemSymbol: item.status.isCompleted ? .checkmarkCircleFill : .circle)
                    .font(.title2)
                    .foregroundStyle(item.status.isCompleted ? Color.haPrimary : Color(uiColor: .tertiaryLabel))
            }
            .buttonStyle(.borderless)
            .disabled(onToggle == nil)
            .accessibilityLabel(Text(item.summary))
            .accessibilityAddTraits(item.status.isCompleted ? .isSelected : [])
            VStack(alignment: .leading, spacing: 2) {
                Text(item.summary)
                    .foregroundStyle(Color(uiColor: item.status.isCompleted ? .secondaryLabel : .label))
                if let description = item.description {
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .lineLimit(3)
                }
                if let due = item.due {
                    Label(dueText(due, calendar: calendar), systemSymbol: .clock)
                        .font(.subheadline)
                        .foregroundStyle(isOverdue ? Color.haErrorColor : Color(uiColor: .secondaryLabel))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .padding(.vertical, DesignSystem.Spaces.half)
    }

    /// A day as "Today" or its date, a moment as its date and time.
    private func dueText(_ due: TodoItemDue, calendar: Calendar) -> String {
        let language = context.presenter.language
        switch due {
        case let .date(components):
            guard let date = calendar.date(from: components) else {
                return ""
            }
            if calendar.isDateInToday(date) {
                return strings.todoToday
            }
            return date.formatted(Date.FormatStyle(
                date: .abbreviated,
                time: .omitted,
                locale: language,
                calendar: calendar
            ))
        case let .dateTime(date):
            var style = Date.FormatStyle(date: .abbreviated, time: .shortened, locale: language, calendar: calendar)
            style.timeZone = calendar.timeZone
            return date.formatted(style)
        }
    }
}

#Preview {
    List {
        DashboardTodoItemRow(
            item: TodoItem(uid: "1", summary: "Milk", due: .date(DateComponents(year: 2026, month: 12, day: 17))),
            onToggle: {}
        )
        DashboardTodoItemRow(item: TodoItem(uid: "2", summary: "Bread", status: .completed), onToggle: {})
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
