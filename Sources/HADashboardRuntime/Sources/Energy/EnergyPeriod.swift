import Foundation

/// How long a stretch the energy dashboard shows: the frontend's period selector.
public enum EnergyPeriod: String, CaseIterable, Sendable {
    case day
    case week
    case month
    case year

    /// What `recorder/statistics_during_period` is asked for within the stretch: hours in a day,
    /// days in a week or a month, months in a year.
    public var statisticsPeriod: String {
        switch self {
        case .day: "hour"
        case .week, .month: "day"
        case .year: "month"
        }
    }

    private var component: Calendar.Component {
        switch self {
        case .day: .day
        case .week: .weekOfYear
        case .month: .month
        case .year: .year
        }
    }

    /// The stretch of this length that holds a moment: its day, its week, its month or its year.
    public func interval(containing date: Date, calendar: Calendar) -> DateInterval {
        calendar.dateInterval(of: component, for: date) ?? DateInterval(start: date, duration: 0)
    }

    /// The stretch before or after the one that holds a moment, by as many as `steps`.
    public func interval(containing date: Date, movedBy steps: Int, calendar: Calendar) -> DateInterval {
        let start = interval(containing: date, calendar: calendar).start
        let moved = calendar.date(byAdding: component, value: steps, to: start) ?? start
        return interval(containing: moved, calendar: calendar)
    }
}
