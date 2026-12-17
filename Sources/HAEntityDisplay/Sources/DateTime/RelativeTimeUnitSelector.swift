import Foundation

/// A port of the frontend's `src/common/util/select-unit.ts`.
public enum RelativeTimeUnitSelector {
    /// Picks the unit a difference between two moments is best counted in, and counts it.
    ///
    /// Up to hours the difference is elapsed time. From days on it is counted on the calendar of
    /// the device's time zone: yesterday evening is "yesterday" an hour into today, and whether
    /// five days back is "last week" depends on the day the user's week starts on.
    public static func selectUnit(
        from: Date,
        to: Date,
        locale: FrontendLocale,
        thresholds: RelativeTimeThresholds = RelativeTimeThresholds(),
        host: HostEnvironment = .current
    ) -> RelativeTimeDifference {
        let secs = from.timeIntervalSince(to)
        if abs(secs) < thresholds.second {
            return RelativeTimeDifference(value: Int(JSNumber.round(secs)), unit: .second)
        }

        let mins = secs / 60
        if abs(mins) < thresholds.minute {
            return RelativeTimeDifference(value: Int(JSNumber.round(mins)), unit: .minute)
        }

        let hours = secs / 3600
        if abs(hours) < thresholds.hour {
            return RelativeTimeDifference(value: Int(JSNumber.round(hours)), unit: .hour)
        }

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = host.timeZone

        // Set time component to zero, which allows us to compare only the days
        let fromDate = calendar.startOfDay(for: from)
        let toDate = calendar.startOfDay(for: to)

        let days = calendar.dateComponents([.day], from: toDate, to: fromDate).day ?? 0
        if days == 0 {
            return RelativeTimeDifference(value: Int(JSNumber.round(hours)), unit: .hour)
        }
        if abs(days) < thresholds.day {
            return RelativeTimeDifference(value: days, unit: .day)
        }

        calendar.firstWeekday = FirstWeekdayResolution.firstWeekdayIndex(locale) + 1
        let fromWeek = startOfWeek(fromDate, calendar: calendar)
        let toWeek = startOfWeek(toDate, calendar: calendar)

        let weeks = (calendar.dateComponents([.day], from: toWeek, to: fromWeek).day ?? 0) / 7
        if weeks == 0 {
            return RelativeTimeDifference(value: days, unit: .day)
        }
        if abs(weeks) < thresholds.week {
            return RelativeTimeDifference(value: weeks, unit: .week)
        }

        let years = calendar.component(.year, from: fromDate) - calendar.component(.year, from: toDate)
        let months = years * 12 + calendar.component(.month, from: fromDate) - calendar.component(.month, from: toDate)
        if months == 0 {
            return RelativeTimeDifference(value: weeks, unit: .week)
        }
        if abs(months) < thresholds.month || years == 0 {
            return RelativeTimeDifference(value: months, unit: .month)
        }

        return RelativeTimeDifference(value: years, unit: .year)
    }

    /// The first day of the week a day is in, date-fns' `startOfWeek`.
    private static func startOfWeek(_ day: Date, calendar: Calendar) -> Date {
        let weekday = calendar.component(.weekday, from: day)
        let daysIntoWeek = (weekday - calendar.firstWeekday + 7) % 7
        return calendar.date(byAdding: .day, value: -daysIntoWeek, to: day) ?? day
    }
}
