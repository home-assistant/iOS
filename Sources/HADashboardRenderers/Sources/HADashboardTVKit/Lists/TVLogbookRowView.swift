#if os(tvOS)
import SwiftUI

/// One thing that happened: to what, what it was, and when.
struct TVLogbookRowView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let row: LogbookRow

    var body: some View {
        let presenter = context.presenter
        let entity = row.entityId.flatMap(context.states.entity)
        let color = theme.color(presenter.themedColor(entity: entity))
        HStack(spacing: 20) {
            MaterialIcon(
                icon: row.entityId.map { presenter.icon(entityId: $0, entity: entity) } ?? .homeAssistantIcon,
                size: 34
            )
            .foregroundStyle(color)
            .frame(width: 56, height: 56)
            .background(color.opacity(0.2), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                TVCardText(text: row.subject)
                    .font(.system(size: 27, weight: .medium))
                TVCardText(
                    text: [row.value, row.cause?.name].compactMap { $0 }.joined(separator: " · "),
                    isSecondary: true
                )
                .font(.system(size: 24))
            }
            .lineLimit(1)
            Spacer(minLength: 0)
            TVCardText(text: time, isSecondary: true)
                .font(.system(size: 25).monospacedDigit())
        }
    }

    /// Only the time for today, the day as well before it.
    private var time: String {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        return calendar.isDateInToday(row.when)
            ? context.presenter.timeText(row.when)
            : context.presenter.shortDateTimeText(row.when)
    }
}
#endif
