#if os(tvOS)
import SwiftUI

/// The events of the next days, day by day.
struct TVCalendarListView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var feed = TVCalendarFeed()

    let card: HADashboardCalendarCard
    let calendar: Calendar

    private static let dayCount = 7

    var body: some View {
        // Another list of days once this one is over.
        TimelineView(.everyMinute) { timeline in
            list(from: calendar.startOfDay(for: timeline.date))
        }
    }

    private func list(from today: Date) -> some View {
        let days = (0 ..< Self.dayCount).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
        let filled = days
            .map { day in (day: day, events: feed.events(on: day, calendar: calendar)) }
            .filter { !$0.events.isEmpty }
        return TVPanel {
            VStack(alignment: .leading, spacing: 24) {
                if let title = card.title, !title.isEmpty {
                    TVCardText(text: title)
                        .font(.system(size: 31, weight: .semibold))
                }
                if filled.isEmpty {
                    TVCardText(text: context.strings.calendarCard.noEvents, isSecondary: true)
                        .font(.system(size: 27))
                }
                ForEach(filled, id: \.day) { day, events in
                    VStack(alignment: .leading, spacing: 16) {
                        TVCardText(text: title(of: day), isSecondary: true)
                            .font(.system(size: 25, weight: .semibold))
                        ForEach(events) { event in
                            TVCalendarEventRow(event: event, card: card, calendar: calendar)
                        }
                    }
                }
            }
        }
        .task(id: today) {
            let end = calendar.date(byAdding: .day, value: Self.dayCount, to: today) ?? today
            await feed.follow(
                card.entities,
                over: DateInterval(start: today, end: max(end, today)),
                calendar: calendar,
                context: context
            )
        }
    }

    private func title(of day: Date) -> String {
        if calendar.isDateInToday(day) {
            return context.strings.calendarToday
        }
        if calendar.isDateInTomorrow(day) {
            return context.strings.calendarTomorrow
        }
        let formatter = DateFormatter()
        formatter.locale = context.presenter.language
        formatter.timeZone = calendar.timeZone
        formatter.setLocalizedDateFormatFromTemplate("EEEEdMMMM")
        return formatter.string(from: day)
    }
}
#endif
