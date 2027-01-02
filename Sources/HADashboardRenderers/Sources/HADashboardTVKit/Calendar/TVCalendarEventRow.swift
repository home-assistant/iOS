#if os(tvOS)
import SwiftUI

/// An event: its title and when it is, beside the colour of its calendar.
struct TVCalendarEventRow: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let event: CalendarEvent
    let card: HADashboardCalendarCard
    let calendar: Calendar
    /// Whether where it is and what is written about it are shown too.
    var showsDetails = false

    var body: some View {
        HStack(alignment: .top, spacing: 20) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(theme.graphColor(card.colorIndex(of: event.entityId)))
                .frame(width: 7)
            VStack(alignment: .leading, spacing: 4) {
                TVCardText(text: event.summary)
                    .font(.system(size: 29, weight: .medium))
                    .lineLimit(showsDetails ? nil : 1)
                TVCardText(text: line, isSecondary: true)
                    .font(.system(size: 25))
                    .lineLimit(1)
                if showsDetails {
                    ForEach([event.location, event.description].compactMap { $0 }, id: \.self) { text in
                        TVCardText(text: text, isSecondary: true)
                            .font(.system(size: 25))
                    }
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private var line: String {
        let time = CalendarEventTimeText.text(
            of: event,
            calendar: calendar,
            locale: context.presenter.language,
            allDay: context.strings.calendarAllDay
        )
        // Which calendar it is of, where there are several to tell apart.
        guard card.entities.count > 1 else {
            return time
        }
        return "\(time) · \(context.entityName(event.entityId))"
    }
}
#endif
