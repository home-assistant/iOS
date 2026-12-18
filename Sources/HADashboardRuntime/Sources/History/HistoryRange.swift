import Foundation

/// The stretches of time the history and logbook pages offer to jump to, as the frontend's date
/// range picker offers them.
public enum HistoryRange: String, CaseIterable, Sendable {
    case lastHour
    case last24Hours
    case today
    case yesterday
    case thisWeek
    case last7Days
    case last30Days

    /// The stretch, as it is at a moment.
    public func interval(now: Date, calendar: Calendar) -> DateInterval {
        let today = calendar.startOfDay(for: now)
        switch self {
        case .lastHour:
            return DateInterval(start: now.addingTimeInterval(-3600), end: now)
        case .last24Hours:
            return DateInterval(start: now.addingTimeInterval(-24 * 3600), end: now)
        case .today:
            return calendar.dateInterval(of: .day, for: now) ?? DateInterval(start: today, end: now)
        case .yesterday:
            let start = calendar.date(byAdding: .day, value: -1, to: today) ?? today
            return DateInterval(start: start, end: today)
        case .thisWeek:
            return calendar.dateInterval(of: .weekOfYear, for: now) ?? DateInterval(start: today, end: now)
        case .last7Days:
            return DateInterval(start: calendar.date(byAdding: .day, value: -7, to: now) ?? now, end: now)
        case .last30Days:
            return DateInterval(start: calendar.date(byAdding: .day, value: -30, to: now) ?? now, end: now)
        }
    }
}
