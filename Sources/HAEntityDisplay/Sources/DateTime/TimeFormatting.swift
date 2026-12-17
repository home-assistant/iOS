import Foundation

/// A port of the frontend's `src/common/datetime/format_time.ts` and `use_am_pm.ts`: times of day
/// on the clock the user chose.
public enum TimeFormatting {
    /// Whether times are written on a 12 hour clock with AM and PM.
    ///
    /// For the `language` and `system` preferences the frontend finds out by writing ten in the
    /// evening and looking for a `10` in the result. This does the same, with the same quirk: a
    /// calendar whose date has a 10 in it that evening answers yes.
    public static func useAmPm(_ locale: FrontendLocale, host: HostEnvironment = .current) -> Bool {
        switch locale.timeFormat {
        case .language, .system:
            let testLocale = locale.timeFormat == .language ? Locale(identifier: locale.language) : host.locale
            return usesAmPm(testLocale, timeZone: host.timeZone)
        case .amPm:
            return true
        case .twentyFour, .unknown:
            return false
        }
    }

    /// Whether a locale writes ten in the evening with a `10` in it. The answer is kept, as the
    /// frontend memoizes it: every time that is formatted asks.
    private static func usesAmPm(_ testLocale: Locale, timeZone: TimeZone) -> Bool {
        let key = testLocale.identifier
        amPmLock.lock()
        defer { amPmLock.unlock() }
        if let cached = amPmByLocale[key] {
            return cached
        }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        // January 1, 2023 22:00:00
        let components = DateComponents(year: 2023, month: 1, day: 1, hour: 22)
        guard let date = calendar.date(from: components) else {
            return false
        }
        // What `toLocaleString` writes: a numeric date and a time with seconds.
        var options = IntlDateTimeFormatOptions()
        options.year = true
        options.month = .numeric
        options.day = .numeric
        options.hour = .numeric
        options.minute = true
        options.second = true
        let test = IntlDateTimeFormat(locale: testLocale, options: options, timeZone: timeZone).format(date)
        // A literal search: other digits that mean 10, such as Persian ones, do not count in
        // JavaScript.
        let result = test.range(of: "10", options: .literal) != nil
        amPmByLocale[key] = result
        return result
    }

    private static let amPmLock = NSLock()
    private static var amPmByLocale: [String: Bool] = [:]

    /// 9:15 PM || 21:15
    public static func formatTime(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.hour = .numeric
        options.minute = true
        options.hourCycle = hourCycle(locale, host: host)
        return format(dateObj, options, locale, config, host: host)
    }

    /// 9:15:24 PM || 21:15:24
    public static func formatTimeWithSeconds(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.hour = hourDigits(locale, host: host)
        options.minute = true
        options.second = true
        options.hourCycle = hourCycle(locale, host: host)
        return format(dateObj, options, locale, config, host: host)
    }

    /// 9:15:24.123 PM || 21:15:24,123
    public static func formatTimeWithMilliseconds(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.hour = hourDigits(locale, host: host)
        options.minute = true
        options.second = true
        options.fractionalSecondDigits = 3
        options.hourCycle = hourCycle(locale, host: host)
        return format(dateObj, options, locale, config, host: host)
    }

    /// Tuesday 7:00 PM || Tuesday 19:00
    public static func formatTimeWeekday(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.weekday = .long
        options.hour = hourDigits(locale, host: host)
        options.minute = true
        options.hourCycle = hourCycle(locale, host: host)
        return format(dateObj, options, locale, config, host: host)
    }

    /// 21:15, whatever the user's language and clock. The locale and configuration only decide the
    /// time zone.
    public static func formatTime24h(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.hour = .numeric
        options.minute = true
        options.hourCycle = .h23
        // The frontend uses en-GB here, because Chrome writes midnight as 24:59 in other locales.
        return IntlDateTimeFormat(
            locale: Locale(identifier: "en-GB"),
            options: options,
            timeZone: TimeZoneResolution.timeZone(locale, config, host: host)
        ).format(dateObj)
    }

    /// `hourCycle: useAmPm(locale) ? "h12" : "h23"`
    static func hourCycle(_ locale: FrontendLocale, host: HostEnvironment) -> IntlDateTimeFormatOptions.HourCycle {
        useAmPm(locale, host: host) ? .h12 : .h23
    }

    /// `hour: useAmPm(locale) ? "numeric" : "2-digit"`
    static func hourDigits(_ locale: FrontendLocale, host: HostEnvironment) -> IntlDateTimeFormatOptions.Digits {
        useAmPm(locale, host: host) ? .numeric : .twoDigit
    }

    /// `new Intl.DateTimeFormat(locale.language, options).format(dateObj)` in the resolved time
    /// zone, which is what every format of the frontend's date and time files comes down to.
    static func format(
        _ dateObj: Date,
        _ options: IntlDateTimeFormatOptions,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment
    ) -> String {
        IntlDateTimeFormat(
            locale: Locale(identifier: locale.language),
            options: options,
            timeZone: TimeZoneResolution.timeZone(locale, config, host: host)
        ).format(dateObj)
    }
}
