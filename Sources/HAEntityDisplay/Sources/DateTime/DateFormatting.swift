import Foundation

/// A port of the frontend's `src/common/datetime/format_date.ts`: dates in the user's language,
/// in the time zone their profile asks for.
public enum DateFormatting {
    /// Tuesday, August 10
    public static func formatDateWeekdayDay(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.weekday = .long
        options.month = .long
        options.day = .numeric
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// August 10, 2021
    public static func formatDate(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.year = true
        options.month = .long
        options.day = .numeric
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// Aug 10, 2021
    public static func formatDateShort(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.year = true
        options.month = .short
        options.day = .numeric
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// 10/08/2021, in the order the user chose for numeric dates.
    ///
    /// The separators stay those of the language: only the order of day, month and year changes.
    public static func formatDateNumeric(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.year = true
        options.month = .numeric
        options.day = .numeric
        let formatter = IntlDateTimeFormat(
            locale: locale.dateFormat == .system ? host.locale : Locale(identifier: locale.language),
            options: options,
            timeZone: TimeZoneResolution.timeZone(locale, config, host: host)
        )

        let order: [IntlDateTimeFormat.Part.PartType]
        switch locale.dateFormat {
        case .language, .system, .unknown:
            return formatter.format(dateObj)
        case .dmy:
            order = [.day, .month, .year]
        case .mdy:
            order = [.month, .day, .year]
        case .ymd:
            order = [.year, .month, .day]
        }

        let parts = formatter.formatToParts(dateObj)

        let literal = parts.first { $0.type == .literal }?.value ?? ""
        func value(_ type: IntlDateTimeFormat.Part.PartType) -> String {
            parts.first { $0.type == type }?.value ?? ""
        }

        var lastLiteral = parts.last?.type == .literal ? parts.last?.value ?? "" : ""

        // Bulgarian ends a date with the abbreviation of "year", which reads wrong after a day.
        if locale.language == "bg", locale.dateFormat == .ymd {
            lastLiteral = ""
        }

        return order.map(value).joined(separator: literal) + lastLiteral
    }

    /// Aug 10
    public static func formatDateVeryShort(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.day = .numeric
        options.month = .short
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// August 2021
    public static func formatDateMonthYear(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.month = .long
        options.year = true
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// August
    public static func formatDateMonth(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.month = .long
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// Aug
    public static func formatDateMonthShort(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.month = .short
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// 2021
    public static func formatDateYear(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.year = true
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// Monday
    public static func formatDateWeekday(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.weekday = .long
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// Mon
    public static func formatDateWeekdayShort(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.weekday = .short
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// Mon, Aug 10
    public static func formatDateWeekdayVeryShortDate(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.weekday = .short
        options.month = .short
        options.day = .numeric
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// Mon, Aug 10, 2021
    public static func formatDateWeekdayShortDate(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.weekday = .short
        options.month = .short
        options.day = .numeric
        options.year = true
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// The date as YYYY-MM-DD. The locale and configuration only decide the time zone.
    public static func formatISODateOnly(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.year = true
        options.month = .twoDigit
        options.day = .twoDigit
        // The frontend uses en-CA, the one locale that writes ISO 8601 dates natively.
        return IntlDateTimeFormat(
            locale: Locale(identifier: "en-CA"),
            options: options,
            timeZone: TimeZoneResolution.timeZone(locale, config, host: host)
        ).format(dateObj)
    }

    /// 2026-08-10/2026-08-15
    public static func formatCallyDateRange(
        _ start: Date,
        _ end: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        let startDate = formatISODateOnly(start, locale, config, host: host)
        let endDate = formatISODateOnly(end, locale, config, host: host)

        return "\(startDate)/\(endDate)"
    }

    /// August 2021, for calendar days anchored to UTC midnight.
    ///
    /// The frontend's date picker hands out days that way and formats its headings in UTC. Read in
    /// a time zone behind UTC, such a day is the evening before, which on the 1st is the wrong
    /// month.
    public static func formatCallyMonthYear(_ dateObj: Date, _ locale: FrontendLocale) -> String {
        var options = IntlDateTimeFormatOptions()
        options.month = .long
        options.year = true
        return IntlDateTimeFormat(
            locale: Locale(identifier: locale.language),
            options: options,
            timeZone: .gmt
        ).format(dateObj)
    }
}
