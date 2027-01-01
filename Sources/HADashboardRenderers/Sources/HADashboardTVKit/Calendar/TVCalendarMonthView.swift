#if os(tvOS)
import SwiftUI

/// A month, with the events of the day the remote is on.
struct TVCalendarMonthView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @StateObject private var feed = TVCalendarFeed()
    @FocusState private var focusedDay: Date?
    /// The day whose events are shown, which stays when focus leaves the days.
    @State private var day: Date
    /// A day of the month shown, which going over a day of the next one does not change.
    @State private var shownMonth: Date
    /// Where the last press left the remote.
    @State private var restingDay: Date?
    @State private var isDayOpen = false

    let card: HADashboardCalendarCard
    let calendar: Calendar

    /// As many events as there is room for beside a month.
    private static let shownEvents = 6

    init(card: HADashboardCalendarCard, calendar: Calendar) {
        self.card = card
        self.calendar = calendar
        let today = calendar.startOfDay(for: Date())
        self._day = State(initialValue: today)
        self._shownMonth = State(initialValue: today)
    }

    var body: some View {
        let month = TVCalendarMonth(containing: shownMonth, calendar: calendar)
        VStack(alignment: .leading, spacing: 18) {
            header
            HStack(alignment: .top, spacing: 56) {
                grid(month)
                    .frame(maxWidth: .infinity)
                agenda
                    .frame(width: 560, alignment: .topLeading)
            }
            // As wide as the card, so that going down from the buttons, which are over the events, finds
            // the days.
            .focusSection()
        }
        .padding(28)
        .background { TVCardBackground() }
        .onChange(of: focusedDay) { previous, focused in
            guard let focused else {
                return
            }
            if previous == nil, month.days.contains(day) {
                // Coming in, the remote goes to the day whose events are shown, wherever it came from.
                focusedDay = day
                restingDay = day
            } else {
                day = focused
            }
        }
        .task(id: month.interval) {
            await feed.follow(card.entities, over: month.interval, calendar: calendar, context: context)
        }
        .fullScreenCover(isPresented: $isDayOpen) {
            TVCalendarDayView(
                title: dayTitle,
                events: feed.events(on: day, calendar: calendar),
                card: card,
                calendar: calendar
            )
            .environmentObject(context)
            .environment(\.dashboardTheme, theme)
        }
    }

    // MARK: - The month

    private var header: some View {
        let strings = context.strings.calendarCard
        return HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 2) {
                if let title = card.title, !title.isEmpty {
                    TVCardText(text: title, isSecondary: true)
                        .font(.system(size: 25))
                }
                TVCardText(text: text(shownMonth, template: "MMMMy"))
                    .font(.system(size: 34, weight: .semibold))
            }
            Spacer(minLength: 0)
            TVPill(title: "", icon: .chevronLeftIcon, accessibilityLabel: strings.previous) { show(monthsAway: -1) }
            TVPill(title: strings.today) { show(calendar.startOfDay(for: Date())) }
            TVPill(title: "", icon: .chevronRightIcon, accessibilityLabel: strings.next) { show(monthsAway: 1) }
        }
        .focusSection()
    }

    private func grid(_ month: TVCalendarMonth) -> some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                ForEach(month.weeks.first ?? [], id: \.self) { day in
                    TVCardText(text: text(day, template: "EEE"), isSecondary: true)
                        .font(.system(size: 23, weight: .medium))
                        .frame(maxWidth: .infinity)
                }
            }
            ForEach(month.weeks, id: \.first) { week in
                HStack(spacing: 10) {
                    ForEach(week, id: \.self) { day in
                        TVCalendarDayCell(
                            number: calendar.component(.day, from: day),
                            colors: colors(on: day),
                            isToday: calendar.isDateInToday(day),
                            isOutside: !month.contains(day),
                            accessibilityLabel: text(day, template: "EEEEdMMMM")
                        ) {
                            isDayOpen = true
                        }
                        .focused($focusedDay, equals: day)
                    }
                }
            }
        }
        .onMoveCommand { move($0, in: month) }
    }

    /// The colour of each calendar with something on a day.
    private func colors(on day: Date) -> [Color] {
        let indexes = Set(feed.events(on: day, calendar: calendar).map { card.colorIndex(of: $0.entityId) })
        return indexes.sorted().prefix(4).map(theme.graphColor)
    }

    /// Past the end of a week is the next one, and past the ends of the month the months beside it. Up
    /// and down leave the card, so that it does not hold on to the remote.
    private func move(_ direction: MoveCommandDirection, in month: TVCalendarMonth) {
        // The system moves the focus before it says which way the press was: one that is not where the
        // last press left it has already gone where it should.
        guard let focusedDay, focusedDay == restingDay, let index = month.days.firstIndex(of: focusedDay) else {
            restingDay = focusedDay
            return
        }
        let column = index % TVCalendarMonth.daysPerWeek
        let step: Int? = switch direction {
        case .left where column == 0: -1
        case .right where column == TVCalendarMonth.daysPerWeek - 1: 1
        default: nil
        }
        guard let step, let next = calendar.date(byAdding: .day, value: step, to: focusedDay) else {
            return
        }
        day = next
        restingDay = next
        if !month.days.contains(next) {
            shownMonth = next
        }
        // Once the days of another month are there to take it.
        Task {
            self.focusedDay = next
        }
    }

    private func show(monthsAway months: Int) {
        guard let start = calendar.dateInterval(of: .month, for: shownMonth)?.start,
              let next = calendar.date(byAdding: .month, value: months, to: start) else {
            return
        }
        show(next)
    }

    private func show(_ day: Date) {
        self.day = day
        shownMonth = day
    }

    // MARK: - The day

    private var agenda: some View {
        let events = feed.events(on: day, calendar: calendar)
        return VStack(alignment: .leading, spacing: 22) {
            TVCardText(text: dayTitle)
                .font(.system(size: 34, weight: .semibold))
            if events.isEmpty {
                TVCardText(text: context.strings.calendarCard.noEvents, isSecondary: true)
                    .font(.system(size: 27))
            }
            ForEach(events.prefix(Self.shownEvents)) { event in
                TVCalendarEventRow(event: event, card: card, calendar: calendar)
            }
            if events.count > Self.shownEvents {
                TVCardText(text: "+\(events.count - Self.shownEvents)", isSecondary: true)
                    .font(.system(size: 27, weight: .medium))
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var dayTitle: String {
        text(day, template: "EEEEdMMMM")
    }

    private func text(_ date: Date, template: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = context.presenter.language
        formatter.timeZone = calendar.timeZone
        formatter.setLocalizedDateFormatFromTemplate(template)
        return formatter.string(from: date)
    }
}
#endif
