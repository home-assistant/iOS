import HADashboardUIKit
import SwiftUI

/// How a schedule's days and times are written for the user, as `src/data/schedule.ts` formats
/// them: on the user's clock and in the locale's week.
enum RegistriesScheduleWords {
    /// A block's time for display (`formatScheduleTime`). Schedules have no time zone, so the time
    /// is shown as it is; on a 24-hour clock the end of the day stays `24:00`.
    static func time(_ time: String, presenter: DashboardEntityPresenter) -> String {
        let minutes = RegistriesScheduleTime.minutes(time)
        guard presenter.usesAmPm, minutes.rounded() == minutes else {
            return time
        }
        return presenter.timeText(hour: Int(minutes) / 60 % 24, minute: Int(minutes) % 60)
    }

    /// The days of the week in the locale's order: `localeWeekdays`.
    static func weekdays(_ locale: Locale) -> [RegistriesScheduleWeekday] {
        RegistriesScheduleWeekday.ordered(firstWeekday: calendar(locale).firstWeekday)
    }

    /// What a day is called (`formatScheduleWeekday`), in full or short.
    static func name(of day: RegistriesScheduleWeekday, locale: Locale, isShort: Bool = false) -> String {
        let calendar = calendar(locale)
        let names = isShort ? calendar.shortStandaloneWeekdaySymbols : calendar.standaloneWeekdaySymbols
        return names.indices.contains(day.index) ? names[day.index] : day.rawValue
    }

    /// Days as a list with "and" (`formatListWithAnds`).
    static func list(_ days: [RegistriesScheduleWeekday], locale: Locale) -> String {
        let formatter = ListFormatter()
        formatter.locale = locale
        let names = days.map { name(of: $0, locale: locale) }
        return formatter.string(from: names) ?? names.joined(separator: ", ")
    }

    private static func calendar(_ locale: Locale) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        return calendar
    }
}
