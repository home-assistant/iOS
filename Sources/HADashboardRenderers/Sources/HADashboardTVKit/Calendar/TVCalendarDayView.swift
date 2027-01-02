#if os(tvOS)
import SwiftUI

/// Everything on a day, over the whole screen, with what the month has no room for.
struct TVCalendarDayView: View {
    @EnvironmentObject private var context: DashboardContext

    let title: String
    let events: [CalendarEvent]
    let card: HADashboardCalendarCard
    let calendar: Calendar

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                TVCardText(text: title)
                    .font(.system(size: 48, weight: .bold))
                if events.isEmpty {
                    TVPanel {
                        TVCardText(text: context.strings.calendarCard.noEvents, isSecondary: true)
                            .font(.system(size: 27))
                    }
                }
                ForEach(events) { event in
                    // Each is a stop, which is what scrolls a long day.
                    TVPanel {
                        TVCalendarEventRow(event: event, card: card, calendar: calendar, showsDetails: true)
                    }
                }
            }
            .padding(.horizontal, TVDashboardMetrics.horizontalMargin)
            .padding(.vertical, TVDashboardMetrics.verticalMargin)
        }
        .background { TVDashboardBackground() }
    }
}
#endif
