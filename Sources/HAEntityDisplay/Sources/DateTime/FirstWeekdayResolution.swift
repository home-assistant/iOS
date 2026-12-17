import Foundation

/// A port of the frontend's `src/common/datetime/first_weekday.ts`.
public enum FirstWeekdayResolution {
    /// The index of the day the user's week starts on, counted from Sunday as `0`.
    ///
    /// The `language` preference asks the language's own calendar; a day the package does not know
    /// is Monday.
    public static func firstWeekdayIndex(_ locale: FrontendLocale) -> Int {
        if locale.firstWeekday == .language {
            var calendar = Calendar(identifier: .gregorian)
            calendar.locale = Locale(identifier: locale.language)
            // Foundation counts weekdays from Sunday as 1.
            return (calendar.firstWeekday - 1) % 7
        }
        return locale.firstWeekday.weekdayIndex ?? 1
    }

    /// The day the user's week starts on, by name.
    public static func firstWeekday(_ locale: FrontendLocale) -> FrontendFirstWeekday {
        let index = firstWeekdayIndex(locale)
        return FrontendFirstWeekday.allCases.first { $0.weekdayIndex == index } ?? .monday
    }
}
