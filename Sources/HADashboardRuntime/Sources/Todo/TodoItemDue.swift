import Foundation

/// When a to-do item is due: on a day, or at a moment.
public enum TodoItemDue: Equatable, Sendable {
    /// A day, as the server writes it (`2026-12-18`), in the home's calendar.
    case date(DateComponents)
    case dateTime(Date)

    /// Reads `due` as the server sends it: `YYYY-MM-DD` or an ISO date and time.
    public init?(value: String?) {
        guard let value, !value.isEmpty else {
            return nil
        }
        let parts = value.split(separator: "-").compactMap { Int($0) }
        if value.count == 10, parts.count == 3 {
            self = .date(DateComponents(year: parts[0], month: parts[1], day: parts[2]))
            return
        }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: value) {
            self = .dateTime(date)
            return
        }
        formatter.formatOptions = [.withInternetDateTime]
        guard let date = formatter.date(from: value) else {
            return nil
        }
        self = .dateTime(date)
    }

    /// The moment it is due by: the end of its day for a day.
    public func deadline(calendar: Calendar) -> Date? {
        switch self {
        case let .date(components):
            calendar.date(from: components).flatMap { calendar.date(byAdding: .day, value: 1, to: $0) }
        case let .dateTime(date):
            date
        }
    }

    /// How the server is told it: `due_date` with `YYYY-MM-DD`, or `due_datetime`.
    public func serviceData(calendar: Calendar) -> (key: String, value: String) {
        switch self {
        case let .date(components):
            return ("due_date", String(
                format: "%04d-%02d-%02d",
                components.year ?? 0,
                components.month ?? 0,
                components.day ?? 0
            ))
        case let .dateTime(date):
            let formatter = ISO8601DateFormatter()
            formatter.timeZone = calendar.timeZone
            return ("due_datetime", formatter.string(from: date))
        }
    }
}
