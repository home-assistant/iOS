import HAKit
import SwiftUI

/// The list of the logbook page: what happened, newest first, a card for each day. The app's
/// side of the frontend's `ha-logbook` in its panel. An entry opens its entity's details.
public struct DashboardLogbookDays: View {
    @EnvironmentObject private var context: DashboardContext

    private let events: [HADashboardValue]
    private let now: Date

    /// - Parameter events: the server's logbook entries, newest first.
    public init(events: [HADashboardValue], now: Date) {
        self.events = events
        self.now = now
    }

    public var body: some View {
        let days = days
        if days.isEmpty {
            HAEmptyStateView(icon: .formatListBulletedIcon, description: context.strings.logbookEmpty)
        } else {
            LazyVStack(spacing: DesignSystem.Spaces.two) {
                ForEach(days, id: \.title) { day in
                    HALogbookCard(title: day.title, entries: day.entries) { entry in
                        if let entityId = entry.id.split(separator: Self.idSeparator).dropFirst().first {
                            context.run(.moreInfo(entityId: String(entityId)))
                        }
                    }
                }
            }
        }
    }

    private struct Day {
        let title: String
        var entries: [HALogbookEntry]
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = context.presenter.timeZone
        return calendar
    }

    /// The entries as the cards draw them, under the day each happened on.
    private var days: [Day] {
        let presenter = context.presenter
        var days: [Day] = []
        var lastDay: Date?
        for (index, event) in events.enumerated() {
            guard let when = event["when"]?.doubleValue.map(Date.init(timeIntervalSince1970:)) else {
                continue
            }
            let entityId = event["entity_id"]?.stringValue ?? ""
            let entity = context.states.entity(entityId)
            let domain = DashboardEntityState.domain(of: entityId)
            let entry = HALogbookEntry(
                id: [String(index), entityId].joined(separator: String(Self.idSeparator)),
                when: when,
                name: entity.map { presenter.name(entityId: entityId, entity: $0) }
                    ?? event["name"]?.stringValue ?? entityId,
                message: event["message"]?.stringValue
                    ?? event["state"]?.stringValue.map { presenter.stateName($0, domain: domain) } ?? "",
                icon: entityId.isEmpty ? nil : presenter.icon(entityId: entityId, entity: entity)
            )
            let day = calendar.startOfDay(for: when)
            if day == lastDay, !days.isEmpty {
                days[days.count - 1].entries.append(entry)
            } else {
                days.append(Day(title: title(of: day), entries: [entry]))
                lastDay = day
            }
        }
        return days
    }

    /// The day in words, after "Today" or "Yesterday" when it is one, as the details' list says it.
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

    private static let idSeparator: Character = "|"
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
        )
        .padding()
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
