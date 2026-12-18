import HAKit
import SwiftUI

/// The list of the activity page: what happened, newest first, under the day it happened on. The
/// app's side of the frontend's `ha-logbook` in its panel. A row is what ``LogbookRow`` makes of
/// an entry; tapping it is the caller's.
public struct DashboardLogbookDays: View {
    @EnvironmentObject private var context: DashboardContext

    private let events: [HADashboardValue]
    private let now: Date
    private let onOpen: (HADashboardValue) -> Void
    /// The rows, worked out once for what was read rather than again each time the states move.
    @State private var cachedDays: [HALogbookListDay]?

    /// - Parameters:
    ///   - events: the server's logbook entries, newest first.
    ///   - onOpen: a row was tapped, with its entry.
    public init(events: [HADashboardValue], now: Date, onOpen: @escaping (HADashboardValue) -> Void) {
        self.events = events
        self.now = now
        self.onOpen = onOpen
    }

    public var body: some View {
        HALogbookList(days: cachedDays ?? days) { entry in
            if let index = Int(entry.id), events.indices.contains(index) {
                onOpen(events[index])
            }
        }
        .onAppear {
            cachedDays = days
        }
        // A new reading comes with a new `now`.
        .onChange(of: "\(events.count)|\(now.timeIntervalSince1970)") { _ in
            cachedDays = days
        }
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = context.presenter.timeZone
        return calendar
    }

    /// The entries as the list draws them, under the day each happened on.
    private var days: [HALogbookListDay] {
        let presenter = context.presenter
        let userNames = LogbookCause.userNames(in: context.states.all)
        var days: [HALogbookListDay] = []
        var current: (day: Date, entries: [HALogbookListEntry])?
        for (index, event) in events.enumerated() {
            guard let row = LogbookRow(entry: event, context: context, userNames: userNames) else {
                continue
            }
            let cause = row.causePhrase(strings: context.strings)
            let entry = HALogbookListEntry(
                id: String(index),
                subject: row.subject,
                value: row.value.flatMap { $0.isEmpty ? nil : $0 },
                valueIsState: row.valueIsState,
                context: row.context,
                cause: cause.map { HALogbookListEntry.Cause(phrase: $0.phrase, name: $0.name) },
                time: presenter.timeWithSecondsText(row.when),
                color: context.logbookColor(of: row),
                icon: context.logbookIcon(of: row),
                isRun: row.category == .automation,
                isUnavailable: row.state == Domain.State.unavailable.rawValue
            )
            let day = calendar.startOfDay(for: row.when)
            if let open = current, open.day == day {
                current?.entries.append(entry)
            } else {
                if let open = current {
                    days.append(HALogbookListDay(
                        id: title(of: open.day),
                        title: title(of: open.day),
                        entries: open.entries
                    ))
                }
                current = (day, [entry])
            }
        }
        if let open = current {
            days.append(HALogbookListDay(id: title(of: open.day), title: title(of: open.day), entries: open.entries))
        }
        return days
    }

    /// `_formatDateHeader`: the date in words, after "Today" or "Yesterday" when it is one.
    private func title(of day: Date) -> String {
        let fullDate = context.presenter.dateText(day)
        let daysAgo = calendar.dateComponents([.day], from: day, to: calendar.startOfDay(for: now)).day ?? 0
        guard daysAgo == 0 || daysAgo == 1 else { return fullDate }
        let formatter = RelativeDateTimeFormatter()
        formatter.dateTimeStyle = .named
        formatter.locale = context.presenter.language
        let relative = formatter.localizedString(from: DateComponents(day: -daysAgo))
        return [relative.leadingCapitalized, fullDate].joined(separator: DashboardEntityPresenter.separator)
    }
}

#Preview {
    let now = Date()
    ScrollView {
        DashboardLogbookDays(
            events: [
                [
                    "entity_id": "light.kitchen",
                    "state": "on",
                    "when": .number(now.addingTimeInterval(-600).timeIntervalSince1970),
                ],
                [
                    "entity_id": "lock.front_door",
                    "state": "unlocked",
                    "when": .number(now.addingTimeInterval(-90000).timeIntervalSince1970),
                ],
            ],
            now: now
        ) { _ in }
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
