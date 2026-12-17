import Foundation

/// `Intl.RelativeTimeFormat` with `numeric: "auto"`, and `Intl.NumberFormat` with `style: "unit"`
/// for the units of time, on top of Foundation's formatters for the same ICU data.
enum IntlRelativeTimeFormat {
    /// `new Intl.RelativeTimeFormat(locale, { numeric: "auto", style }).format(value, unit)`:
    /// "in 5 minutes", "2 hours ago", "yesterday", "now".
    static func format(_ value: Int, _ unit: RelativeTimeUnit, locale: Locale, style: RelativeTimeStyle) -> String {
        let key = Key(locale: locale.identifier, style: style)
        lock.lock()
        defer { lock.unlock() }
        let formatter: RelativeDateTimeFormatter
        if let cached = relativeFormatters[key] {
            formatter = cached
        } else {
            formatter = RelativeDateTimeFormatter()
            formatter.locale = locale
            formatter.calendar = calendar(locale: locale)
            // "numeric: auto" uses a word where the language has one.
            formatter.dateTimeStyle = .named
            switch style {
            case .long: formatter.unitsStyle = .full
            case .short: formatter.unitsStyle = .short
            case .narrow: formatter.unitsStyle = .abbreviated
            }
            relativeFormatters[key] = formatter
        }
        return formatter.localizedString(from: components(value, unit))
    }

    /// `Intl.NumberFormat(locale, { style: "unit", unit, unitDisplay: style }).format(value)`:
    /// "5 minutes", "5 min", "5m".
    static func formatUnit(_ value: Int, _ unit: RelativeTimeUnit, locale: Locale, style: RelativeTimeStyle) -> String {
        let key = Key(locale: locale.identifier, style: style)
        lock.lock()
        defer { lock.unlock() }
        let formatter: DateComponentsFormatter
        if let cached = unitFormatters[key] {
            formatter = cached
        } else {
            formatter = DateComponentsFormatter()
            formatter.calendar = calendar(locale: locale)
            // A zero is written too: "0 seconds".
            formatter.zeroFormattingBehavior = []
            switch style {
            case .long: formatter.unitsStyle = .full
            case .short: formatter.unitsStyle = .short
            case .narrow: formatter.unitsStyle = .abbreviated
            }
            unitFormatters[key] = formatter
        }
        formatter.allowedUnits = calendarUnit(unit)
        return formatter.string(from: components(value, unit)) ?? String(value)
    }

    private struct Key: Hashable {
        var locale: String
        var style: RelativeTimeStyle
    }

    // The formatters are costly to make and are not documented as safe to share between threads,
    // so they are kept and only used under the lock.
    private static let lock = NSLock()
    private static var relativeFormatters: [Key: RelativeDateTimeFormatter] = [:]
    private static var unitFormatters: [Key: DateComponentsFormatter] = [:]

    private static func calendar(locale: Locale) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        return calendar
    }

    private static func components(_ value: Int, _ unit: RelativeTimeUnit) -> DateComponents {
        switch unit {
        case .second: return DateComponents(second: value)
        case .minute: return DateComponents(minute: value)
        case .hour: return DateComponents(hour: value)
        case .day: return DateComponents(day: value)
        case .week: return DateComponents(weekOfMonth: value)
        case .month: return DateComponents(month: value)
        // Foundation has no quarters. The frontend never selects them either.
        case .quarter: return DateComponents(month: value * 3)
        case .year: return DateComponents(year: value)
        }
    }

    private static func calendarUnit(_ unit: RelativeTimeUnit) -> NSCalendar.Unit {
        switch unit {
        case .second: return .second
        case .minute: return .minute
        case .hour: return .hour
        case .day: return .day
        case .week: return .weekOfMonth
        case .month, .quarter: return .month
        case .year: return .year
        }
    }
}
