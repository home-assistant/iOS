import Foundation

/// The stretch the energy dashboard shows, as the frontend holds it: from the start of its first
/// day to the last millisecond of its last day (`endOfDay`), in the calendar given, which carries
/// the time zone the user reads dates in.
public struct EnergyDateRange: Equatable, Sendable {
    public var start: Date
    public var end: Date

    public init(start: Date, end: Date) {
        self.start = start
        self.end = end
    }

    /// Two stretches are the same to the millisecond, the frontend's resolution, so that an end
    /// a millisecond before midnight reached by different arithmetic still matches.
    public static func == (lhs: EnergyDateRange, rhs: EnergyDateRange) -> Bool {
        milliseconds(since1970: lhs.start) == milliseconds(since1970: rhs.start)
            && milliseconds(since1970: lhs.end) == milliseconds(since1970: rhs.end)
    }

    private static func milliseconds(since1970 date: Date) -> Int64 {
        Int64((date.timeIntervalSince1970 * 1000).rounded())
    }

    // MARK: Statistics

    /// The parts statistics are asked for in: the frontend's `getSuggestedPeriod`. Months for a
    /// run of whole months over 35 days, days for more than 2 days, else hours. For live power
    /// (`fine`), days over 64 days, hours over 8, else 5 minutes. An open end is `now`.
    public static func suggestedPeriod(
        start: Date,
        end: Date?,
        fine: Bool = false,
        now: Date = Date(),
        calendar: Calendar
    ) -> EnergyStatisticsPeriod {
        let days = wholeDays(from: start, to: end ?? now, calendar)
        if fine {
            return days > 64 ? .day : days > 8 ? .hour : .fiveMinutes
        }
        if isFirstDayOfMonth(start, calendar), end.map({ isLastDayOfMonth($0, calendar) }) ?? true, days > 35 {
            return .month
        }
        return days > 2 ? .day : .hour
    }

    public func suggestedPeriod(fine: Bool = false, calendar: Calendar) -> EnergyStatisticsPeriod {
        Self.suggestedPeriod(start: start, end: end, fine: fine, calendar: calendar)
    }

    /// The stretch it is compared with. The previous one ends a millisecond before this one
    /// starts and is as many whole months long, for a run of whole months, else as many days. A
    /// year over year one is this one a year earlier.
    public func compareRange(_ mode: EnergyCompareMode, calendar: Calendar) -> EnergyDateRange {
        switch mode {
        case .previous:
            let compareStart: Date
            if Self.isFirstDayOfMonth(start, calendar), Self.isLastDayOfMonth(end, calendar) {
                let months = calendar.dateComponents([.month], from: start, to: end).month ?? 0
                compareStart = calendar.date(byAdding: .month, value: -months - 1, to: start) ?? start
            } else {
                let days = Self.wholeDays(from: start, to: end, calendar)
                compareStart = calendar.date(byAdding: .day, value: -(days + 1), to: start) ?? start
            }
            return EnergyDateRange(start: compareStart, end: start.addingTimeInterval(-0.001))
        case .yearOverYear:
            return EnergyDateRange(
                start: calendar.date(byAdding: .year, value: -1, to: start) ?? start,
                end: calendar.date(byAdding: .year, value: -1, to: end) ?? end
            )
        }
    }

    // MARK: Period selector

    /// What shape the stretch has, for its title.
    public func kind(calendar: Calendar) -> EnergyRangeKind {
        if Self.wholeDays(from: start, to: end, calendar) == 0 {
            return .day
        }
        guard Self.isFirstDayOfMonth(start, calendar), Self.isLastDayOfMonth(end, calendar) else {
            return .other
        }
        let months = calendar.dateComponents([.month], from: start, to: end).month ?? 0
        switch months {
        case 0:
            return .month
        case 2 where (calendar.component(.month, from: start) - 1).isMultiple(of: 3):
            return .quarter
        case 11:
            return calendar.component(.year, from: start) == calendar.component(.year, from: end)
                ? .year : .twelveMonths
        default:
            return .months
        }
    }

    /// The years under the title, `nil` when none is shown: for any kind but a year, the start's
    /// year when it is not the current one, and the end's year too when it differs.
    public func subtitleYears(now: Date = Date(), calendar: Calendar) -> (start: Int, end: Int?)? {
        let startYear = calendar.component(.year, from: start)
        let endYear = calendar.component(.year, from: end)
        let showsStartYear = calendar.component(.year, from: now) != startYear
        let showsBothYears = endYear != startYear
        guard kind(calendar: calendar) != .year, showsStartYear || showsBothYears else {
            return nil
        }
        return (startYear, showsBothYears ? endYear : nil)
    }

    /// The stretch before or after: by as many whole months for a run of whole months (ending at
    /// the end of a month), by as many days for whole days, else by its exact length (the
    /// frontend's `shiftDateRange`).
    public func shifted(forward: Bool, calendar: Calendar) -> EnergyDateRange {
        let sign = forward ? 1 : -1
        if Self.isFirstDayOfMonth(start, calendar), Self.isLastDayOfMonth(end, calendar) {
            let months = ((calendar.dateComponents([.month], from: start, to: end).month ?? 0) + 1) * sign
            let movedEnd = calendar.date(byAdding: .month, value: months, to: end) ?? end
            return EnergyDateRange(
                start: calendar.date(byAdding: .month, value: months, to: start) ?? start,
                end: Self.endOfMonth(movedEnd, calendar)
            )
        }
        // The frontend only compares the milliseconds with those of the start and end of a day.
        if Self.milliseconds(start) == 0, Self.milliseconds(end) == 999 {
            let days = (Self.wholeDays(from: start, to: end, calendar) + 1) * sign
            return EnergyDateRange(
                start: calendar.date(byAdding: .day, value: days, to: start) ?? start,
                end: calendar.date(byAdding: .day, value: days, to: end) ?? end
            )
        }
        let length = end.timeIntervalSince(start) * Double(sign)
        return EnergyDateRange(start: start.addingTimeInterval(length), end: end.addingTimeInterval(length))
    }

    /// The stretch of the same shape that holds today, for the selector's "Now": this month,
    /// quarter or year, the last twelve months, as many months ending with this one, this week,
    /// or as many days ending today.
    public func containingNow(_ now: Date = Date(), calendar: Calendar) -> EnergyDateRange {
        switch kind(calendar: calendar) {
        case .month:
            return EnergyRangePreset.thisMonth.range(now: now, calendar: calendar)
        case .quarter:
            return EnergyRangePreset.thisQuarter.range(now: now, calendar: calendar)
        case .year:
            return EnergyRangePreset.thisYear.range(now: now, calendar: calendar)
        case .twelveMonths:
            return EnergyRangePreset.last12Months.range(now: now, calendar: calendar)
        case .months:
            let months = calendar.dateComponents([.month], from: Self.startOfMonth(start, calendar), to: end)
                .month ?? 0
            let first = Self.startOfMonth(now, calendar)
            return EnergyDateRange(
                start: calendar.date(byAdding: .month, value: -months, to: first) ?? first,
                end: Self.endOfMonth(now, calendar)
            )
        case .day, .other:
            if let week = calendar.dateInterval(of: .weekOfYear, for: end),
               abs(week.start.timeIntervalSince(start)) < 0.0005,
               abs(week.end.addingTimeInterval(-0.001).timeIntervalSince(end)) < 0.0005 {
                return EnergyRangePreset.thisWeek.range(now: now, calendar: calendar)
            }
            let days = Self.wholeDays(from: start, to: end, calendar)
            let first = calendar.date(byAdding: .day, value: -days, to: now) ?? now
            return EnergyDateRange(start: calendar.startOfDay(for: first), end: Self.endOfDay(now, calendar))
        }
    }

    // MARK: Calendar helpers

    static func wholeDays(from start: Date, to end: Date, _ calendar: Calendar) -> Int {
        calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }

    static func isFirstDayOfMonth(_ date: Date, _ calendar: Calendar) -> Bool {
        calendar.component(.day, from: date) == 1
    }

    static func isLastDayOfMonth(_ date: Date, _ calendar: Calendar) -> Bool {
        calendar.component(.day, from: date) == calendar.range(of: .day, in: .month, for: date)?.count
    }

    static func startOfMonth(_ date: Date, _ calendar: Calendar) -> Date {
        calendar.dateInterval(of: .month, for: date)?.start ?? date
    }

    static func endOfMonth(_ date: Date, _ calendar: Calendar) -> Date {
        (calendar.dateInterval(of: .month, for: date)?.end ?? date).addingTimeInterval(-0.001)
    }

    static func endOfDay(_ date: Date, _ calendar: Calendar) -> Date {
        (calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: date)) ?? date)
            .addingTimeInterval(-0.001)
    }

    private static func milliseconds(_ date: Date) -> Int {
        let total = Int((date.timeIntervalSince1970 * 1000).rounded())
        return ((total % 1000) + 1000) % 1000
    }
}
