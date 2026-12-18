import Foundation

/// A stretch the date picker offers by name, in its order: the frontend's `RANGE_KEYS`. Its raw
/// value is what the frontend remembers as the default period.
public enum EnergyRangePreset: String, CaseIterable, Sendable {
    case today
    case yesterday
    case thisWeek = "this_week"
    case thisMonth = "this_month"
    case thisQuarter = "this_quarter"
    case thisYear = "this_year"
    case last7Days = "now-7d"
    case last30Days = "now-30d"
    case last365Days = "now-365d"
    case last12Months = "now-12m"

    /// The stretch it names at a moment, from the start of its first day to the end of its last
    /// (the frontend's `calcDateRange`, then whole days).
    public func range(now: Date, calendar: Calendar) -> EnergyDateRange {
        let start: Date
        let end: Date
        switch self {
        case .today:
            (start, end) = (now, now)
        case .yesterday:
            let day = calendar.date(byAdding: .day, value: -1, to: now) ?? now
            (start, end) = (day, day)
        case .thisWeek:
            let week = calendar.dateInterval(of: .weekOfYear, for: now)
            (start, end) = (week?.start ?? now, (week?.end ?? now).addingTimeInterval(-0.001))
        case .thisMonth:
            (start, end) = (EnergyDateRange.startOfMonth(now, calendar), EnergyDateRange.endOfMonth(now, calendar))
        case .thisQuarter:
            let month = calendar.component(.month, from: now)
            let first = EnergyDateRange.startOfMonth(now, calendar)
            let quarterStart = calendar.date(byAdding: .month, value: -((month - 1) % 3), to: first) ?? first
            let quarterLast = calendar.date(byAdding: .month, value: 2, to: quarterStart) ?? quarterStart
            (start, end) = (quarterStart, EnergyDateRange.endOfMonth(quarterLast, calendar))
        case .thisYear:
            let year = calendar.dateInterval(of: .year, for: now)
            (start, end) = (year?.start ?? now, (year?.end ?? now).addingTimeInterval(-0.001))
        case .last7Days:
            (start, end) = (calendar.date(byAdding: .day, value: -7, to: now) ?? now, now)
        case .last30Days:
            (start, end) = (calendar.date(byAdding: .day, value: -30, to: now) ?? now, now)
        case .last365Days:
            (start, end) = (calendar.date(byAdding: .day, value: -365, to: now) ?? now, now)
        case .last12Months:
            let first = EnergyDateRange.startOfMonth(now, calendar)
            (start, end) = (
                calendar.date(byAdding: .month, value: -11, to: first) ?? first,
                EnergyDateRange.endOfMonth(now, calendar)
            )
        }
        return EnergyDateRange(
            start: calendar.startOfDay(for: start),
            end: EnergyDateRange.endOfDay(end, calendar)
        )
    }

    /// The stretch the statistics views open on with this preset remembered: before 01:00 "today"
    /// opens on yesterday, since the day's first hourly statistic only exists from then on. The
    /// Now view, which rolls over at midnight, never does.
    public func initialRange(now: Date, calendar: Calendar, midnightRollover: Bool) -> EnergyDateRange {
        let firstStatistic = calendar.date(byAdding: .hour, value: 1, to: calendar.startOfDay(for: now)) ?? now
        if self == .today, !midnightRollover, now < firstStatistic {
            return Self.yesterday.range(now: now, calendar: calendar)
        }
        return range(now: now, calendar: calendar)
    }
}
