import SwiftUI

/// The `calendar` card: the events of its calendars by month, by day or as a week's list, as the
/// frontend's `hui-calendar-card` draws them on a narrow card. The events of the period shown are
/// followed as they change; a tap on one opens its details, as the calendar page does.
struct DashboardCalendarCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardCalendarEventDetails) private var eventDetails
    @Environment(\.dashboardCalendarEventEditor) private var eventEditor
    @Environment(\.dashboardNow) private var fixedNow
    private let card: HADashboardCalendarCard

    @State private var view: HAFullCalendarView
    @State private var date: Date?
    @State private var events: [String: [CalendarEvent]] = [:]
    @State private var openEvent: CalendarEvent?
    @State private var isAdding = false

    /// The views a calendar card offers: `hui-calendar-card`'s `views`.
    static let views: [HAFullCalendarView] = [.dayGridMonth, .dayGridDay, .listWeek]

    init(card: HADashboardCalendarCard) {
        self.card = card
        self._view = State(initialValue: Self.initialView(card.initialView))
    }

    /// The view the card opens on: the one it names when the card offers it, else the month.
    static func initialView(_ view: HADashboardCalendarView?) -> HAFullCalendarView {
        view.flatMap { HAFullCalendarView(rawValue: $0.rawValue) }.flatMap { views.contains($0) ? $0 : nil }
            ?? .dayGridMonth
    }

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        calendar.locale = context.presenter.language
        return calendar
    }

    private var now: Date {
        fixedNow ?? Date()
    }

    var body: some View {
        let calendar = calendar
        let shown = date ?? now
        let range = HAFullCalendar.range(of: view, around: shown, calendar: calendar)
        let canAdd = card.showsAddEvent == true && eventEditor != nil && card.entities.contains { entityId in
            let features = (context.states.entity(entityId)?.attributes.dictionary["supported_features"] as? NSNumber)?
                .intValue ?? 0
            return CalendarEntityFeature.createEvent.isSupported(by: features)
        }
        HACard(header: card.title) {
            HAFullCalendar(
                view: $view,
                date: Binding(get: { date ?? now }, set: { date = $0 }),
                events: card.entities.enumerated().flatMap { index, entityId in
                    let color = FrontendColors(rawValue: "--color-\(index % CalendarSources.colorCount + 1)")?.color
                        ?? .haPrimary
                    return (events[entityId] ?? []).map { event in
                        HACalendarCardEvent(
                            id: "\(entityId)|\(event.id)",
                            title: event.summary,
                            start: event.start,
                            end: event.end,
                            color: color,
                            isAllDay: event.isAllDay
                        )
                    }
                },
                views: Self.views,
                calendar: calendar,
                locale: context.presenter.language,
                now: now,
                strings: HAFullCalendarStrings(context.strings.calendarCard),
                onEvent: { tapped in
                    let event = card.entities.lazy.flatMap { entityId in
                        (events[entityId] ?? []).filter { tapped.id == "\(entityId)|\($0.id)" }
                    }.first
                    guard let event else {
                        return
                    }
                    if eventDetails != nil {
                        openEvent = event
                    } else {
                        context.run(.moreInfo(entityId: event.entityId))
                    }
                },
                onAdd: canAdd ? { isAdding = true } : nil
            )
            .padding([.horizontal, .bottom], DesignSystem.Spaces.one)
            .padding(.top, card.title == nil ? DesignSystem.Spaces.two : .zero)
        }
        .sheet(item: $openEvent) { event in
            eventDetails?(event)
                .haSystemText()
                .haLeavesPageBackground()
                .environmentObject(context)
        }
        .sheet(isPresented: $isAdding) {
            eventEditor?(
                view == .dayGridMonth && !calendar.isDate(shown, equalTo: now, toGranularity: .month)
                    ? range.start : shown
            )
            .haSystemText()
            .haLeavesPageBackground()
            .environmentObject(context)
        }
        // The days on screen, for each calendar of the card, followed as they change.
        .task(id: "\(view.rawValue)|\(range.start.timeIntervalSince1970)|\(card.entities)") {
            await follow(range)
        }
    }

    private func follow(_ range: DateInterval) async {
        let calendar = calendar
        let context = context
        await withTaskGroup(of: Void.self) { group in
            for entityId in Set(card.entities) {
                group.addTask { @MainActor in
                    for await values in context.calendarEvents(entityId, range.start, range.end) {
                        events[entityId] = values.compactMap {
                            CalendarEvent(value: $0, entityId: entityId, calendar: calendar)
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: calendar\nentities: [calendar.family]"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
