import Foundation

/// An event of a calendar (`CalendarEventApiData`), with the moments it spans.
public struct CalendarEvent: Identifiable, Equatable, Sendable {
    public var id: String {
        "\(entityId)|\(uid ?? summary)|\(recurrenceId ?? "")|\(start.timeIntervalSince1970)"
    }

    /// The calendar it is in.
    public let entityId: String
    public let uid: String?
    /// Which occurrence of a repeating event this is.
    public let recurrenceId: String?
    public let summary: String
    public let start: Date
    /// Where it ends: exclusive, the day after its last one for an all-day event.
    public let end: Date
    /// Whether it lasts whole days, given as dates without a time.
    public let isAllDay: Bool
    public let rrule: String?
    public let description: String?
    public let location: String?
    public let status: CalendarEventStatus

    public init(
        entityId: String,
        uid: String? = nil,
        recurrenceId: String? = nil,
        summary: String,
        start: Date,
        end: Date,
        isAllDay: Bool = false,
        rrule: String? = nil,
        description: String? = nil,
        location: String? = nil,
        status: CalendarEventStatus = .unknown
    ) {
        self.entityId = entityId
        self.uid = uid
        self.recurrenceId = recurrenceId
        self.summary = summary
        self.start = start
        self.end = end
        self.isAllDay = isAllDay
        self.rrule = rrule
        self.description = description
        self.location = location
        self.status = status
    }

    /// Reads an event as the server sends it (`normalizeSubscriptionEventData`): a date is a
    /// string, or `{dateTime}` or `{date}`. A day is read in the home's calendar.
    public init?(value: HADashboardValue, entityId: String, calendar: Calendar) {
        guard let startText = Self.dateText(value["start"]), let endText = Self.dateText(value["end"]),
              let start = Self.date(startText, calendar: calendar),
              let end = Self.date(endText, calendar: calendar) else {
            return nil
        }
        func text(_ key: String) -> String? {
            value[key]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
        }
        self.init(
            entityId: entityId,
            uid: text("uid"),
            recurrenceId: text("recurrence_id"),
            summary: value["summary"]?.stringValue ?? "",
            start: start,
            end: end,
            isAllDay: Self.isDay(startText),
            rrule: text("rrule"),
            description: text("description"),
            location: text("location"),
            status: CalendarEventStatus(value: value["status"]?.stringValue)
        )
    }

    /// Whether it is a repeating event, whose changes ask which occurrences they are about.
    public var isRecurring: Bool {
        rrule != nil || recurrenceId != nil
    }

    /// Whether it happens on a day: it starts before the day ends and ends after it starts.
    public func happens(on day: Date, calendar: Calendar) -> Bool {
        let dayStart = calendar.startOfDay(for: day)
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else {
            return false
        }
        return start < dayEnd && (end > dayStart || (end == start && start >= dayStart))
    }

    private static func dateText(_ value: HADashboardValue?) -> String? {
        value?.stringValue ?? value?["dateTime"]?.stringValue ?? value?["date"]?.stringValue
    }

    private static func isDay(_ text: String) -> Bool {
        text.count == 10 && !text.contains("T")
    }

    private static func date(_ text: String, calendar: Calendar) -> Date? {
        if isDay(text) {
            let parts = text.split(separator: "-").compactMap { Int($0) }
            guard parts.count == 3 else {
                return nil
            }
            return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
        }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: text) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: text)
    }
}
