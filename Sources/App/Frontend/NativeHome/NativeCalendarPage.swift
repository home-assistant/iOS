import HADashboardUI
import Shared
import SwiftUI

/// The calendar page (`ha-panel-calendar`), drawn the way the system's calendar is: a month to
/// pick a day from, with a dot for each calendar that has something on a day, and the day's
/// events under it. An event opens its details; the bar has Today, the calendars shown (as the
/// frontend's list of calendars to tick), and Add event where a calendar takes new ones. The
/// events of the month on screen are followed as they change.
struct NativeCalendarPage<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    @ObservedObject private var states: DashboardStateStore
    @State private var selection: DateComponents
    @State private var visibleMonth: DateComponents
    @State private var events: [String: [CalendarEvent]] = [:]
    @State private var hidden: Set<String>
    @State private var openEvent: CalendarEvent?
    @State private var editor: EditorTarget?
    /// What this page's bell is called as a transition source.
    @State private var notificationsSourceID = NativeHomeMenuItem.newNotificationsSourceID()

    private let title: String
    private let barItems: BarItems

    /// An editor open over the page: for a new event, or for one to change.
    private struct EditorTarget: Identifiable {
        let id = UUID()
        let event: CalendarEvent?
    }

    init(viewModel: NativeHomeViewModel, title: String, @ToolbarContentBuilder barItems: () -> BarItems) {
        self.viewModel = viewModel
        self.states = viewModel.context.states
        var calendar = Calendar.current
        calendar.timeZone = viewModel.context.presenter.timeZone
        let today = calendar.dateComponents([.year, .month, .day], from: Date())
        self._selection = State(initialValue: today)
        self._visibleMonth = State(initialValue: DateComponents(year: today.year, month: today.month))
        let hidden = UserDefaults.standard.stringArray(forKey: Self.hiddenKey(viewModel)) ?? []
        self._hidden = State(initialValue: Set(hidden))
        self.title = title
        self.barItems = barItems()
    }

    /// The calendars the user unticked, as the frontend keeps them (`deSelectedCalendars`).
    private static func hiddenKey(_ viewModel: NativeHomeViewModel) -> String {
        "nativeHome.calendarHidden.\(viewModel.server.identifier.rawValue)"
    }

    private var context: DashboardContext {
        viewModel.context
    }

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        return calendar
    }

    var body: some View {
        let sources = CalendarSources.calendars(entities: states.all, presenter: context.presenter)
        let shown = sources.filter { !hidden.contains($0.entityId) }
        let colors = Dictionary(uniqueKeysWithValues: sources.map { ($0.entityId, color(of: $0)) })
        let allEvents = shown.flatMap { events[$0.entityId] ?? [] }
        let day = calendar.date(from: selection) ?? Date()
        NavigationStack {
            Group {
                if sources.isEmpty {
                    HAEmptyStateView(icon: .calendarIcon, description: L10n.NativeHome.Calendar.noCalendars) {}
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        Section {
                            HACalendarMonthView(
                                selection: $selection,
                                visibleMonth: $visibleMonth,
                                dots: dots(allEvents, colors: colors),
                                calendar: calendar,
                                locale: context.presenter.language
                            )
                            // The month keeps its own margins above its name and under its last
                            // week, so the row adds none; at the sides, enough for the month's
                            // name and arrows to sit off the card's edges.
                            .listRowInsets(EdgeInsets(
                                top: .zero,
                                leading: DesignSystem.Spaces.oneAndHalf,
                                bottom: .zero,
                                trailing: DesignSystem.Spaces.oneAndHalf
                            ))
                        }
                        Section {
                            let dayEvents = events(of: allEvents, on: day)
                            if dayEvents.isEmpty {
                                Text(L10n.NativeHome.Calendar.noEvents)
                                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                            }
                            ForEach(dayEvents) { event in
                                Button {
                                    openEvent = event
                                } label: {
                                    NativeCalendarEventRow(
                                        event: event,
                                        color: colors[event.entityId] ?? .haPrimary,
                                        time: timeText(of: event)
                                    )
                                }
                            }
                        } header: {
                            dayHeader(day)
                        }
                    }
                    .listStyle(.insetGrouped)
                    // The day's events read as the month's, not as a separate block further down.
                    .modify { view in
                        if #available(iOS 17.0, *) {
                            view.listSectionSpacing(.compact)
                        } else {
                            view
                        }
                    }
                }
            }
            .navigationTitle(title)
            .nativeHomeBarStyle()
            .toolbar {
                barItems
                ToolbarItem(placement: .topBarTrailing) {
                    calendarsMenu(sources, colors: colors)
                }
                if sources.contains(where: { $0.supports(.createEvent) }) {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            editor = EditorTarget(event: nil)
                        } label: {
                            Label(L10n.NativeHome.Calendar.addEvent, systemSymbol: .plus)
                        }
                    }
                }
                NativeHomeMenuItem(
                    viewModel: viewModel,
                    editTitle: nil,
                    onEdit: {},
                    notificationsSourceID: notificationsSourceID
                )
            }
            .sheet(item: $openEvent) { event in
                NativeCalendarEventDetail(
                    event: event,
                    source: sources.first { $0.entityId == event.entityId },
                    color: colors[event.entityId] ?? .haPrimary,
                    time: timeText(of: event),
                    onEdit: {
                        openEvent = nil
                        editor = EditorTarget(event: event)
                    }
                )
                .environmentObject(context)
            }
            .sheet(item: $editor) { target in
                NativeCalendarEventEditor(
                    event: target.event,
                    day: day,
                    calendars: sources.filter { $0.supports(.createEvent) },
                    calendar: calendar
                )
                .environmentObject(context)
            }
        }
        .nativeHomeEnvironment(viewModel)
        // The month on screen, a week either side, for each calendar shown, followed as it changes.
        .task(id: "\(visibleMonth.year ?? 0)-\(visibleMonth.month ?? 0)|\(shown.map(\.entityId))") {
            await follow(shown)
        }
    }

    /// The day picked, and Today to go back to it.
    private func dayHeader(_ day: Date) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.one) {
            Text(day.formatted(Date.FormatStyle(
                date: .complete,
                time: .omitted,
                locale: context.presenter.language,
                calendar: calendar
            )))
            .font(.headline)
            .foregroundStyle(Color(uiColor: .label))
            Spacer(minLength: .zero)
            if !calendar.isDateInToday(day) {
                Button(L10n.NativeHome.Calendar.today) {
                    selection = calendar.dateComponents([.year, .month, .day], from: Date())
                }
                .font(.subheadline.weight(.semibold))
                .buttonStyle(.borderless)
            }
        }
        // A title for the day, not a grouped list's small capitals label.
        .textCase(nil)
        .padding(.bottom, DesignSystem.Spaces.half)
    }

    // MARK: - Reading

    private func follow(_ sources: [CalendarSource]) async {
        guard let monthStart = calendar.date(from: visibleMonth),
              let start = calendar.date(byAdding: .day, value: -7, to: monthStart),
              let end = calendar.date(byAdding: DateComponents(month: 1, day: 7), to: monthStart) else {
            return
        }
        let calendar = calendar
        let context = context
        await withTaskGroup(of: Void.self) { group in
            for source in sources {
                group.addTask { @MainActor in
                    for await values in context.calendarEvents(source.entityId, start, end) {
                        events[source.entityId] = values.compactMap {
                            CalendarEvent(value: $0, entityId: source.entityId, calendar: calendar)
                        }
                    }
                }
            }
        }
    }

    /// A day's events: the all-day ones first, then by when they start.
    private func events(of all: [CalendarEvent], on day: Date) -> [CalendarEvent] {
        all.filter { $0.happens(on: day, calendar: calendar) }
            .sorted { lhs, rhs in
                if lhs.isAllDay != rhs.isAllDay {
                    return lhs.isAllDay
                }
                return lhs.start < rhs.start
            }
    }

    /// The colours of the calendars with something on each day, once each.
    private func dots(_ all: [CalendarEvent], colors: [String: Color]) -> [DateComponents: [Color]] {
        var calendarsByDay: [DateComponents: [String]] = [:]
        for event in all {
            var day = calendar.startOfDay(for: event.start)
            // A day at most a month and a half ahead, for an event that runs on.
            for _ in 0 ..< 45 {
                guard event.happens(on: day, calendar: calendar) else {
                    break
                }
                let key = calendar.dateComponents([.year, .month, .day], from: day)
                if calendarsByDay[key]?.contains(event.entityId) != true {
                    calendarsByDay[key, default: []].append(event.entityId)
                }
                guard let next = calendar.date(byAdding: .day, value: 1, to: day) else {
                    break
                }
                day = next
            }
        }
        return calendarsByDay.mapValues { ids in ids.sorted().compactMap { colors[$0] } }
    }

    // MARK: - Words and colours

    private func color(of source: CalendarSource) -> Color {
        FrontendColors(rawValue: "--color-\(source.colorIndex)")?.color ?? .haPrimary
    }

    /// "All day", "09:00 – 10:00", or the days and times of an event that spans several.
    private func timeText(of event: CalendarEvent) -> String {
        let locale = context.presenter.language
        var time = Date.FormatStyle(date: .omitted, time: .shortened, locale: locale, calendar: calendar)
        time.timeZone = calendar.timeZone
        var dateTime = Date.FormatStyle(date: .abbreviated, time: .shortened, locale: locale, calendar: calendar)
        dateTime.timeZone = calendar.timeZone
        if event.isAllDay {
            let lastDay = calendar.date(byAdding: .day, value: -1, to: event.end) ?? event.end
            guard !calendar.isDate(event.start, inSameDayAs: lastDay) else {
                return L10n.NativeHome.Calendar.allDay
            }
            let date = Date.FormatStyle(date: .abbreviated, time: .omitted, locale: locale, calendar: calendar)
            return "\(event.start.formatted(date)) – \(lastDay.formatted(date))"
        }
        if calendar.isDate(event.start, inSameDayAs: event.end) {
            return "\(event.start.formatted(time)) – \(event.end.formatted(time))"
        }
        return "\(event.start.formatted(dateTime)) – \(event.end.formatted(dateTime))"
    }

    // MARK: - Calendars shown

    private func calendarsMenu(_ sources: [CalendarSource], colors: [String: Color]) -> some View {
        Menu {
            Section(L10n.NativeHome.Calendar.calendars) {
                ForEach(sources) { source in
                    // A button with a tick: a toggle in a bar's menu does not take a tap.
                    Button {
                        if hidden.contains(source.entityId) {
                            hidden.remove(source.entityId)
                        } else {
                            hidden.insert(source.entityId)
                        }
                        UserDefaults.standard.set(Array(hidden).sorted(), forKey: Self.hiddenKey(viewModel))
                    } label: {
                        if hidden.contains(source.entityId) {
                            Text(source.name)
                        } else {
                            Label(source.name, systemSymbol: .checkmark)
                        }
                    }
                }
            }
        } label: {
            Label(L10n.NativeHome.Calendar.calendars, systemSymbol: .calendar)
        }
    }
}

#Preview {
    NativeCalendarPage(viewModel: NativeHomeViewModel(server: ServerFixture.standard), title: "Calendar") {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    }
}
