import Foundation

/// An event as the editor makes it (`CalendarEventMutableParams`), and the messages that create,
/// change and remove events (`calendar/event/create`, `update`, `delete`).
public struct CalendarEventDraft: Equatable, Sendable {
    public var summary: String
    public var isAllDay: Bool
    public var start: Date
    /// For an all-day event, its last day, as the editor shows it; the server is sent the day after.
    public var end: Date
    public var rrule: String?
    public var description: String
    public var location: String

    public init(
        summary: String = "",
        isAllDay: Bool = false,
        start: Date,
        end: Date,
        rrule: String? = nil,
        description: String = "",
        location: String = ""
    ) {
        self.summary = summary
        self.isAllDay = isAllDay
        self.start = start
        self.end = end
        self.rrule = rrule
        self.description = description
        self.location = location
    }

    /// The editor's start for an event: its own times, an all-day event's last day as its end.
    public init(event: CalendarEvent, calendar: Calendar) {
        let end = event.isAllDay ? calendar.date(byAdding: .day, value: -1, to: event.end) ?? event.end : event.end
        self.init(
            summary: event.summary,
            isAllDay: event.isAllDay,
            start: event.start,
            end: end,
            rrule: event.rrule,
            description: event.description ?? "",
            location: event.location ?? ""
        )
    }

    /// A new event on a day: the next hour, for an hour (`startOfHour` + 1h).
    public static func new(on day: Date, now: Date, calendar: Calendar) -> CalendarEventDraft {
        let time = calendar.dateComponents([.hour], from: now)
        var components = calendar.dateComponents([.year, .month, .day], from: day)
        components.hour = min((time.hour ?? 9) + 1, 23)
        let start = calendar.date(from: components) ?? now
        return CalendarEventDraft(start: start, end: start.addingTimeInterval(3600))
    }

    /// Whether it can be saved: a summary, and an end that does not come before its start.
    public var isValid: Bool {
        !summary.trimmingCharacters(in: .whitespaces).isEmpty && end >= start
    }

    /// `event`: days as `YYYY-MM-DD` (the end the day after the last), moments in the home's zone.
    public func event(calendar: Calendar) -> HADashboardValue {
        var event: [String: HADashboardValue] = ["summary": .string(summary.trimmingCharacters(in: .whitespaces))]
        if isAllDay {
            event["dtstart"] = .string(Self.day(start, calendar: calendar))
            let after = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: end)) ?? end
            event["dtend"] = .string(Self.day(after, calendar: calendar))
        } else {
            let formatter = ISO8601DateFormatter()
            formatter.timeZone = calendar.timeZone
            event["dtstart"] = .string(formatter.string(from: start))
            event["dtend"] = .string(formatter.string(from: end))
        }
        if let rrule, !rrule.isEmpty {
            event["rrule"] = .string(rrule)
        }
        if !description.isEmpty {
            event["description"] = .string(description)
        }
        if !location.isEmpty {
            event["location"] = .string(location)
        }
        return .object(event)
    }

    private static func day(_ date: Date, calendar: Calendar) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
    }
}
