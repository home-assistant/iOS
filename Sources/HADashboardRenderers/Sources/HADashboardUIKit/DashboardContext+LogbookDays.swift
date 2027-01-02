import SwiftUI

extension DashboardContext {
    /// The server's logbook entries as a list draws them, under the day each happened on. A row's
    /// id is its entry's place among the ones given.
    ///
    /// - Parameter nameDetail: how much of where an entity is the rows say.
    func logbookDays(
        of events: [HADashboardValue],
        now: Date,
        nameDetail: HADashboardLogbookNameDetail = .area
    ) -> [HALogbookListDay] {
        let userNames = LogbookCause.userNames(in: states.all)
        let calendar = logbookCalendar
        var days: [(day: Date, entries: [HALogbookListEntry])] = []
        for (index, event) in events.enumerated() {
            guard let row = LogbookRow(entry: event, context: self, userNames: userNames) else {
                continue
            }
            let entry = HALogbookListEntry(
                id: String(index),
                subject: row.subject,
                value: row.value.flatMap { $0.isEmpty ? nil : $0 },
                valueIsState: row.valueIsState,
                context: row.context(for: nameDetail),
                cause: row.causePhrase(strings: strings).map { cause in
                    HALogbookListEntry.Cause(
                        phrase: cause.phrase,
                        name: cause.name,
                        badge: row.cause.map(logbookBadge)
                    )
                },
                time: presenter.timeWithSecondsText(row.when),
                color: nameDetail == .none ? logbookStateColor(of: row) : logbookColor(of: row),
                icon: logbookIcon(of: row),
                isRun: row.category == .automation,
                isUnavailable: row.state == Domain.State.unavailable.rawValue
            )
            let day = calendar.startOfDay(for: row.when)
            if days.last?.day == day {
                days[days.count - 1].entries.append(entry)
            } else {
                days.append((day, [entry]))
            }
        }
        return days.map { day, entries in
            let title = logbookDayTitle(day, now: now)
            return HALogbookListDay(id: title, title: title, entries: entries)
        }
    }

    /// `_formatDateHeader`: the date in words, after "Today" or "Yesterday" when it is one.
    func logbookDayTitle(_ date: Date, now: Date) -> String {
        let fullDate = presenter.dateText(date)
        let calendar = logbookCalendar
        let daysAgo = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: date),
            to: calendar.startOfDay(for: now)
        ).day ?? 0
        guard daysAgo == 0 || daysAgo == 1 else {
            return fullDate
        }
        let formatter = RelativeDateTimeFormatter()
        formatter.dateTimeStyle = .named
        formatter.locale = presenter.language
        let relative = formatter.localizedString(from: DateComponents(day: -daysAgo))
        return [relative.leadingCapitalized, fullDate].joined(separator: DashboardEntityPresenter.separator)
    }

    /// The calendar the activity's days are told apart with: the server's days.
    var logbookCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = presenter.timeZone
        return calendar
    }

    /// What stands for a cause: a person's initials, anything else's icon.
    func logbookBadge(for cause: LogbookCause) -> HALogbookCause {
        if cause.kind == .user {
            return .user(initials: LogbookCause.initials(of: cause.name))
        }
        if let icon = cause.kind.icon {
            return .icon(icon)
        }
        return .icon(cause.domain.flatMap(Domain.init(rawValue:)).map(describer.domainIcon) ?? .puzzleIcon)
    }

    /// The colour of a state on the line of one entity's activity, which is its colour in the
    /// history's bands.
    private func logbookStateColor(of row: LogbookRow) -> Color {
        guard let state = row.state, let entity = row.entityId.flatMap(states.entity) else {
            return .haDisabled
        }
        return HistoryTimelineColor.color(forState: state, of: entity)
    }
}
