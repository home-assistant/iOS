#if os(tvOS)
import Foundation

/// The days a month is drawn with: whole weeks, from the one its first day is in to the one its last
/// day is in.
struct TVCalendarMonth: Equatable {
    /// Every day drawn, by when it starts.
    let days: [Date]
    let interval: DateInterval
    /// The month itself, which the days of its first and last week can be outside of.
    let month: DateInterval

    static let daysPerWeek = 7

    init(containing date: Date, calendar: Calendar) {
        let month = calendar.dateInterval(of: .month, for: date) ?? DateInterval(start: date, duration: 0)
        let start = calendar.dateInterval(of: .weekOfMonth, for: month.start)?.start ?? month.start
        var days: [Date] = []
        var day = start
        while day < month.end || !days.count.isMultiple(of: Self.daysPerWeek) {
            days.append(day)
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else {
                break
            }
            day = next
        }
        self.days = days
        self.interval = DateInterval(start: start, end: max(day, start))
        self.month = month
    }

    var weeks: [[Date]] {
        stride(from: 0, to: days.count, by: Self.daysPerWeek).map { start in
            Array(days[start ..< min(start + Self.daysPerWeek, days.count)])
        }
    }

    func contains(_ day: Date) -> Bool {
        day >= month.start && day < month.end
    }
}
#endif
