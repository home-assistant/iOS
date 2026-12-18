import Foundation

/// The stretches of time the history and logbook pages offer to jump to: the presets of the
/// frontend's `ha-date-range-nav` with `extended-presets`, in its order (`calcDateRange`).
public enum HistoryRange: String, CaseIterable, Sendable {
    case today
    case yesterday
    case thisWeek = "this_week"
    case thisMonth = "this_month"
    case thisYear = "this_year"
    case lastHour = "now-1h"
    case last12Hours = "now-12h"
    case last24Hours = "now-24h"
    case last7Days = "now-7d"
    case last30Days = "now-30d"

    /// The stretch, as it is at a moment. A stretch of whole days ends at the last millisecond of
    /// its last day, as the frontend's `endOfDay`.
    public func interval(now: Date, calendar: Calendar) -> DateInterval {
        func whole(_ component: Calendar.Component, of date: Date) -> DateInterval {
            let interval = calendar.dateInterval(of: component, for: date) ?? DateInterval(start: date, duration: 0)
            return DateInterval(start: interval.start, end: interval.end.addingTimeInterval(-HistoryRange.millisecond))
        }
        switch self {
        case .today:
            return whole(.day, of: now)
        case .yesterday:
            return whole(.day, of: calendar.date(byAdding: .day, value: -1, to: now) ?? now)
        case .thisWeek:
            return whole(.weekOfYear, of: now)
        case .thisMonth:
            return whole(.month, of: now)
        case .thisYear:
            return whole(.year, of: now)
        case .lastHour:
            return DateInterval(start: now.addingTimeInterval(-3600), end: now)
        case .last12Hours:
            return DateInterval(start: now.addingTimeInterval(-12 * 3600), end: now)
        case .last24Hours:
            return DateInterval(start: now.addingTimeInterval(-24 * 3600), end: now)
        case .last7Days:
            return DateInterval(start: calendar.date(byAdding: .day, value: -7, to: now) ?? now, end: now)
        case .last30Days:
            return DateInterval(start: calendar.date(byAdding: .day, value: -30, to: now) ?? now, end: now)
        }
    }

    /// The stretch before or after, as the date range's arrows step (`shiftDateRange`): whole
    /// months by months, whole days by days, anything else by its own length.
    public static func shift(_ interval: DateInterval, by steps: Int, calendar: Calendar) -> DateInterval {
        let start = interval.start, end = interval.end
        let startOfMonth = calendar.dateInterval(of: .month, for: start)?.start
        let endOfMonth = calendar.dateInterval(of: .month, for: end).map { $0.end.addingTimeInterval(-millisecond) }
        if start == startOfMonth, abs(end.timeIntervalSince(endOfMonth ?? .distantPast)) < 0.0005 {
            let months = (calendar.dateComponents([.month], from: start, to: end).month ?? 0) + 1
            let newStart = calendar.date(byAdding: .month, value: months * steps, to: start) ?? start
            let lastMonth = calendar.date(byAdding: .month, value: months - 1, to: newStart) ?? newStart
            let newEnd = (calendar.dateInterval(of: .month, for: lastMonth)?.end ?? newStart)
                .addingTimeInterval(-millisecond)
            return DateInterval(start: newStart, end: newEnd)
        }
        let startOfDay = calendar.startOfDay(for: start)
        let endOfDay = (calendar.dateInterval(of: .day, for: end)?.end ?? end).addingTimeInterval(-millisecond)
        if start == startOfDay, abs(end.timeIntervalSince(endOfDay)) < 0.0005 {
            let days = (calendar.dateComponents([.day], from: start, to: end).day ?? 0) + 1
            return DateInterval(
                start: calendar.date(byAdding: .day, value: days * steps, to: start) ?? start,
                end: calendar.date(byAdding: .day, value: days * steps, to: end) ?? end
            )
        }
        let duration = interval.duration * Double(steps)
        return DateInterval(start: start.addingTimeInterval(duration), end: end.addingTimeInterval(duration))
    }

    private static let millisecond = 0.001
}
