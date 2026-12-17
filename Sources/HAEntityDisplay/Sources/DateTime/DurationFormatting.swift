import Foundation

/// A port of the frontend's `src/common/datetime/format_duration.ts`: durations as a clock or in
/// words.
public enum DurationFormatting {
    /// A duration as a clock with its largest field leading: `1 day 2:03:04`, `1:02:03`, `2:03`,
    /// `4 seconds`, `5 milliseconds`. `nil` for a duration of nothing.
    public static func formatNumericDuration(_ locale: FrontendLocale, _ duration: DurationData) -> String? {
        let days = duration.days ?? 0
        let hours = duration.hours ?? 0
        let minutes = duration.minutes ?? 0
        let seconds = duration.seconds ?? 0
        let milliseconds = duration.milliseconds ?? 0
        let foundationLocale = Locale(identifier: locale.language)

        func unit(_ field: DurationField, _ value: Double) -> String {
            field.duration(value).formatted(
                .units(allowed: [field.unit], width: .wide, zeroValueUnits: .show(length: 1)).locale(foundationLocale)
            )
        }

        if days > 0 {
            return "\(unit(.days, days)) \(JSNumber.string(from: hours)):\(leftPad(minutes)):\(leftPad(seconds))"
        }
        if hours > 0 {
            return "\(JSNumber.string(from: hours)):\(leftPad(minutes)):\(leftPad(seconds))"
        }
        if minutes > 0 {
            return "\(JSNumber.string(from: minutes)):\(leftPad(seconds))"
        }
        if seconds > 0 {
            return unit(.seconds, seconds)
        }
        if milliseconds > 0 {
            return unit(.milliseconds, milliseconds)
        }
        return nil
    }

    /// 1 day, 2 hours, 3 minutes, 4 seconds
    ///
    /// - Throws: ``DurationFormatError`` for fields that are not whole numbers of one sign.
    public static func formatDurationLong(_ locale: FrontendLocale, _ duration: DurationData) throws -> String {
        try durationFormat(locale, .long).format(duration)
    }

    /// 1d 2h 3m 4s
    ///
    /// - Throws: ``DurationFormatError`` for fields that are not whole numbers of one sign.
    public static func formatDurationNarrow(_ locale: FrontendLocale, _ duration: DurationData) throws -> String {
        try durationFormat(locale, .narrow).format(duration)
    }

    /// 1:02:03, without the hours when there are none.
    ///
    /// - Throws: ``DurationFormatError`` for fields that are not whole numbers of one sign.
    public static func formatDurationDigital(_ locale: FrontendLocale, _ duration: DurationData) throws -> String {
        try durationFormat(locale, .digital).format(duration)
    }

    /// The state of a duration sensor in words: `1.5` hours is `1h 30m`.
    ///
    /// The value is split into its unit and the next smaller one, and its own unit is written even
    /// when it is zero (`0h 15m`).
    ///
    /// - Parameters:
    ///   - duration: The state, a number as text.
    ///   - unit: The unit the state is in.
    ///   - precision: The number of decimals the value is rounded to before it is split.
    /// - Throws: ``DurationFormatError`` when the value is not a number, or is a negative fraction.
    ///   The frontend then writes the state as a plain number.
    public static func formatDuration(
        _ locale: FrontendLocale,
        _ duration: String,
        _ unit: DurationUnit,
        _ precision: Int? = nil
    ) throws -> String {
        let value = precision.map { NumberRounding.round(JSNumber.parseFloat(duration), precision: $0) }
            ?? JSNumber.parseFloat(duration)

        switch unit {
        case .days:
            let days = value.rounded(.down)
            let hours = ((value - days) * 24).rounded(.down)
            return try durationFormat(locale, .narrow, always: .days)
                .format(DurationData(days: days, hours: hours))
        case .hours:
            let hours = value.rounded(.down)
            let minutes = ((value - hours) * 60).rounded(.down)
            return try durationFormat(locale, .narrow, always: .hours)
                .format(DurationData(hours: hours, minutes: minutes))
        case .minutes:
            let minutes = value.rounded(.down)
            let seconds = ((value - minutes) * 60).rounded(.down)
            return try durationFormat(locale, .narrow, always: .minutes)
                .format(DurationData(minutes: minutes, seconds: seconds))
        }
    }

    private static func durationFormat(
        _ locale: FrontendLocale,
        _ style: IntlDurationFormat.Style,
        always: DurationField? = nil
    ) -> IntlDurationFormat {
        IntlDurationFormat(locale: Locale(identifier: locale.language), style: style, alwaysDisplayed: always)
    }

    private static func leftPad(_ num: Double) -> String {
        num < 10 ? "0\(JSNumber.string(from: num))" : JSNumber.string(from: num)
    }
}
