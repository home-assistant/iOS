#if !os(watchOS)
import Foundation

/// Where a chart's time axis puts its marks: at round times, a handful of them whatever the span.
///
/// Frontend counterpart: none of its own. The frontend's charts leave this to ECharts, whose time
/// scale picks the interval the same way: about five steps across the span, each rounded down to
/// a round number of days, hours, minutes or seconds.
public enum HATimeAxisTicks {
    /// - Parameters:
    ///   - timeZone: The zone whose midnights the marks are counted from, so that they fall on
    ///     whole hours where the reader lives.
    ///   - approximateCount: How many steps to aim for. ECharts aims for five.
    /// - Returns: The marks between the two dates, both included, oldest first.
    public static func dates(
        from start: Date,
        to end: Date,
        timeZone: TimeZone = .current,
        approximateCount: Int = 5
    ) -> [Date] {
        let span = end.timeIntervalSince(start)
        guard span > 0, approximateCount > 0 else { return [] }
        let step = interval(forApproximate: span / Double(approximateCount))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        if step >= Self.day {
            // Days are counted on the calendar, so a mark stays at midnight across a clock change.
            let days = Int(step / Self.day)
            var marks: [Date] = []
            var mark = calendar.startOfDay(for: start)
            while mark <= end {
                if mark >= start {
                    marks.append(mark)
                }
                guard let next = calendar.date(byAdding: .day, value: days, to: mark) else { break }
                mark = next
            }
            return marks
        }
        let midnight = calendar.startOfDay(for: start)
        let first = (start.timeIntervalSince(midnight) / step).rounded(.up)
        return stride(from: first * step, through: end.timeIntervalSince(midnight), by: step)
            .map { midnight.addingTimeInterval($0) }
    }

    private static let minute: TimeInterval = 60
    private static let hour: TimeInterval = 3600
    private static let day: TimeInterval = 86400

    /// The round interval at or under a rough one, as ECharts picks it for each unit.
    static func interval(forApproximate rough: TimeInterval) -> TimeInterval {
        if rough >= day {
            return day * largest(in: [16, 7, 4, 2, 1], under: rough / day, thresholds: [16, 7.5, 3.5, 1.5])
        }
        if rough >= hour * 0.75 {
            return hour * largest(in: [12, 6, 4, 2, 1], under: rough / hour, thresholds: [12, 6, 3.5, 2])
        }
        if rough >= minute * 0.75 {
            return minute * largest(
                in: [30, 20, 15, 10, 5, 2, 1],
                under: rough / minute,
                thresholds: [30, 20, 15, 10, 5, 2]
            )
        }
        return largest(in: [30, 20, 15, 10, 5, 2, 1], under: Swift.max(rough, 1), thresholds: [30, 20, 15, 10, 5, 2])
    }

    /// The first step whose threshold the value is over, or the smallest step.
    private static func largest(in steps: [Double], under value: Double, thresholds: [Double]) -> Double {
        for (step, threshold) in zip(steps, thresholds) where value > threshold {
            return step
        }
        return steps[steps.count - 1]
    }
}
#endif
