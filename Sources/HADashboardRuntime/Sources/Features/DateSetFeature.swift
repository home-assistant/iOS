import Foundation
import HAKit

/// The `date-set` feature: a button that opens a calendar, and sets the day picked on a date, a
/// date and time, or an `input_datetime` that has a date. The frontend's
/// `hui-date-set-card-feature`.
public enum DateSetFeature {
    /// The earliest day the calendar offers: the frontend's `min`.
    public static let earliestDay = DateTimeEntityValue.Day(year: 1970, month: 1, day: 1)

    public static func supports(_ entity: HAEntity) -> Bool {
        switch Domain(rawValue: entity.domain) {
        case .inputDatetime: DashboardEntityAttributes(entity).bool("has_date") == true
        case .dateTime, .date: true
        default: false
        }
    }

    /// Nothing to change on an entity that is unavailable or does not know its date.
    public static func isDisabled(_ entity: HAEntity) -> Bool {
        [Domain.State.unavailable, .unknown].map(\.rawValue).contains(entity.state)
    }

    /// The day the calendar opens on: the one the entity holds.
    public static func day(of entity: HAEntity, calendar: Calendar) -> DateTimeEntityValue.Day? {
        DateTimeEntityValue(
            domain: Domain(rawValue: entity.domain) ?? .date,
            state: entity.state,
            attributes: entity.attributes.dictionary,
            calendar: calendar
        )?.day
    }

    /// The action that sets the entity to a day, and what it is sent with besides the entity.
    ///
    /// Only the day changes: a date and time keeps its time of day, on the calendar's clock, and
    /// is sent as an instant in UTC; an `input_datetime` is sent the date alone. `nil` for a date
    /// and time whose state is not one.
    public static func request(
        _ day: DateTimeEntityValue.Day,
        for entity: HAEntity,
        calendar: Calendar
    ) -> (service: Service, data: [String: HADashboardValue])? {
        switch Domain(rawValue: entity.domain) {
        case .inputDatetime:
            return (.setDatetime, ["date": .string(day.text)])
        case .date:
            return (.setValue, ["date": .string(day.text)])
        case .dateTime:
            guard let instant = instant(entity.state) else {
                return nil
            }
            var parts = calendar.dateComponents(
                [.year, .month, .day, .hour, .minute, .second, .nanosecond],
                from: instant
            )
            parts.year = day.year
            parts.month = day.month
            parts.day = day.day
            return calendar.date(from: parts).map { (.setValue, ["datetime": .string(isoFormatter.string(from: $0))]) }
        default:
            return nil
        }
    }

    /// `Date.toISOString`: UTC, with milliseconds.
    private static let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static func instant(_ text: String) -> Date? {
        ISO8601DateFormatter().date(from: text) ?? isoFormatter.date(from: text)
    }
}
