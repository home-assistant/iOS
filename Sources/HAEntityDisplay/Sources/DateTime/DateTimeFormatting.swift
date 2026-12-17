import Foundation

/// A port of the frontend's `src/common/datetime/format_date_time.ts`: a date and a time together.
///
/// The examples show the fields, not the punctuation: how a date and a time are joined ("at", a
/// comma) is the language's business.
public enum DateTimeFormatting {
    /// August 9, 2021, 8:23 AM
    public static func formatDateTime(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.year = true
        options.month = .long
        options.day = .numeric
        options.hour = TimeFormatting.hourDigits(locale, host: host)
        options.minute = true
        options.hourCycle = TimeFormatting.hourCycle(locale, host: host)
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// A long date and time as the device writes them, with no user preference involved.
    public static func formatDateTimeWithBrowserDefaults(
        _ dateObj: Date,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.year = true
        options.month = .long
        options.day = .numeric
        options.hour = .twoDigit
        options.minute = true
        return IntlDateTimeFormat(locale: host.locale, options: options, timeZone: host.timeZone).format(dateObj)
    }

    /// Aug 9, 2021, 8:23 AM
    public static func formatShortDateTimeWithYear(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.year = true
        options.month = .short
        options.day = .numeric
        options.hour = TimeFormatting.hourDigits(locale, host: host)
        options.minute = true
        options.hourCycle = TimeFormatting.hourCycle(locale, host: host)
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// Aug 9, 8:23 AM
    public static func formatShortDateTime(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.month = .short
        options.day = .numeric
        options.hour = TimeFormatting.hourDigits(locale, host: host)
        options.minute = true
        options.hourCycle = TimeFormatting.hourCycle(locale, host: host)
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// Aug 9, 8:23:15 AM
    public static func formatShortDateTimeWithSeconds(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.month = .short
        options.day = .numeric
        options.hour = TimeFormatting.hourDigits(locale, host: host)
        options.minute = true
        options.second = true
        options.hourCycle = TimeFormatting.hourCycle(locale, host: host)
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// ``formatShortDateTime(_:_:_:host:)`` for a date in the current year, and
    /// ``formatShortDateTimeWithYear(_:_:_:host:)`` for any other.
    public static func formatShortDateTimeWithConditionalYear(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = host.timeZone
        if calendar.component(.year, from: host.now()) == calendar.component(.year, from: dateObj) {
            return formatShortDateTime(dateObj, locale, config, host: host)
        }
        return formatShortDateTimeWithYear(dateObj, locale, config, host: host)
    }

    /// August 9, 2021, 8:23:15 AM
    public static func formatDateTimeWithSeconds(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        var options = IntlDateTimeFormatOptions()
        options.year = true
        options.month = .long
        options.day = .numeric
        options.hour = TimeFormatting.hourDigits(locale, host: host)
        options.minute = true
        options.second = true
        options.hourCycle = TimeFormatting.hourCycle(locale, host: host)
        return TimeFormatting.format(dateObj, options, locale, config, host: host)
    }

    /// 9/8/2021, 8:23 AM
    public static func formatDateTimeNumeric(
        _ dateObj: Date,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        let date = DateFormatting.formatDateNumeric(dateObj, locale, config, host: host)
        let time = TimeFormatting.formatTime(dateObj, locale, config, host: host)
        return "\(date), \(time)"
    }
}
