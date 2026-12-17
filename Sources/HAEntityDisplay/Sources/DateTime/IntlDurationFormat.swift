import Foundation

/// `new Intl.DurationFormat(locale, options)` for the options the frontend uses.
///
/// Foundation's own duration formats carry fields over into each other (90 minutes become 1 hour
/// 30), which `Intl.DurationFormat` never does. So this is built the way the frontend builds its
/// fallback for browsers without `Intl.DurationFormat`: each field is formatted as a number with a
/// unit, and the fields are joined with the locale's list pattern for units.
struct IntlDurationFormat {
    enum Style {
        case long
        case narrow
        /// A clock: `1:02:03`. The hours are left out when they are zero, as with
        /// `hoursDisplay: "auto"`.
        case digital
    }

    var locale: Locale
    var style: Style
    /// The field that is written even when it is zero, `<field>Display: "always"`.
    var alwaysDisplayed: DurationField?

    func format(_ duration: DurationData) throws -> String {
        let negative = try Self.isNegativeDuration(duration)
        switch style {
        case .long:
            return units(duration, negative: negative, width: .wide)
        case .narrow:
            return units(duration, negative: negative, width: .narrow)
        case .digital:
            return digital(duration, negative: negative)
        }
    }

    /// Throws like `Intl.DurationFormat` on fractions, NaN and mixed signs.
    private static func isNegativeDuration(_ duration: DurationData) throws -> Bool {
        let values = DurationField.allCases.map { $0.value(in: duration) ?? 0 }
        let negative = values.contains { $0 < 0 }
        if !values.allSatisfy(JSNumber.isInteger) || (negative && values.contains { $0 > 0 }) {
            throw DurationFormatError.invalidDuration
        }
        return negative
    }

    private func units(_ duration: DurationData, negative: Bool, width: Duration.UnitsFormatStyle.UnitWidth) -> String {
        var parts: [String] = []
        for field in DurationField.allCases {
            let value = abs(field.value(in: duration) ?? 0)
            if value != 0 || alwaysDisplayed == field {
                // Like Intl.DurationFormat, only the first unit shows the sign
                let signed = negative && parts.isEmpty
                if signed, value == 0 {
                    // A duration has no negative zero, which is what a negative duration leads
                    // with when its first field is zero.
                    parts.append(Self.negated(unit(field, value, width: width), locale: locale))
                } else {
                    parts.append(unit(field, signed ? -value : value, width: width))
                }
            }
        }
        return UnitListPattern.pattern(locale: locale, width: width).join(parts.map(isolated))
    }

    private func unit(_ field: DurationField, _ value: Double, width: Duration.UnitsFormatStyle.UnitWidth) -> String {
        field.duration(value).formatted(
            .units(allowed: [field.unit], width: width, zeroValueUnits: .show(length: 1)).locale(locale)
        )
    }

    private func digital(_ duration: DurationData, negative: Bool) -> String {
        let days = abs(duration.days ?? 0)
        let hours = abs(duration.hours ?? 0)
        let minutes = abs(duration.minutes ?? 0)
        let seconds = abs(duration.seconds ?? 0) + abs(duration.milliseconds ?? 0) / 1000
        let separator = Self.timeSeparator(locale: locale)
        let twoDigits = FloatingPointFormatStyle<Double>(locale: locale)
            .precision(.integerAndFractionLength(integerLimits: 2..., fractionLimits: 0 ... 3))
            .grouping(.never)
        var time = minutes.formatted(twoDigits) + separator + seconds.formatted(twoDigits)
        if hours != 0 {
            let plain = FloatingPointFormatStyle<Double>(locale: locale)
                .precision(.fractionLength(0))
                .grouping(.never)
            time = hours.formatted(plain) + separator + time
        }
        guard days != 0 else {
            return isolated(negative ? Self.negated(time, locale: locale) : time)
        }
        let day = unit(.days, negative ? -days : days, width: .abbreviated)
        return UnitListPattern.pattern(locale: locale, width: .abbreviated).join([day, time].map(isolated))
    }

    /// In a language written right to left, a piece that has left-to-right text in it (a Latin
    /// unit such as "ms", or the mark that keeps a minus sign in front of its number) is wrapped
    /// in directional isolates, so it does not reorder its neighbours. WebKit's
    /// `Intl.DurationFormat` writes them, and they are invisible.
    private func isolated(_ piece: String) -> String {
        guard locale.language.characterDirection == .rightToLeft else {
            return piece
        }
        let hasLeftToRightText = piece.unicodeScalars.contains { scalar in
            scalar == "\u{200E}" || (scalar.isASCII && scalar.properties.isAlphabetic)
        }
        return hasLeftToRightText ? "\u{2068}\(piece)\u{2069}" : piece
    }

    /// The character a locale puts between the hours, minutes and seconds of a duration: a colon
    /// in most, a period in some. `Intl.DurationFormat` takes it from the locale's number symbols,
    /// which Foundation does not expose, so it is read off the locale's 24 hour time instead.
    private static func timeSeparator(locale: Locale) -> String {
        let pattern = DateFormatter.dateFormat(fromTemplate: "Hmm", options: 0, locale: locale) ?? ""
        guard let hour = pattern.lastIndex(of: "H"), let minute = pattern.firstIndex(of: "m"), hour < minute else {
            return ":"
        }
        let separator = pattern[pattern.index(after: hour) ..< minute]
        return separator.isEmpty || separator.contains("'") ? ":" : String(separator)
    }

    /// A time with the locale's minus sign in front, the way the locale writes a negative number.
    private static func negated(_ time: String, locale: Locale) -> String {
        let one = FloatingPointFormatStyle<Double>(locale: locale).precision(.fractionLength(0))
        let positive = 1.0.formatted(one)
        let negative = (-1.0).formatted(one)
        guard negative.hasSuffix(positive) else {
            return "-" + time
        }
        return String(negative.dropLast(positive.count)) + time
    }
}
