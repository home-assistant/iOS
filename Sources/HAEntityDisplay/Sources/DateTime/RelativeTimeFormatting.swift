import Foundation

/// A port of the frontend's `src/common/datetime/relative_time.ts`: how long ago or how far ahead
/// a moment is, in words.
public enum RelativeTimeFormatting {
    /// The distance from one moment to another in words.
    ///
    /// - Parameters:
    ///   - from: The moment being described.
    ///   - locale: The user's language, and the day their week starts on.
    ///   - to: The moment it is described from. The current time when `nil`.
    ///   - includeTense: Whether the words say which way the distance goes ("5 minutes ago",
    ///     "in 5 minutes", "yesterday") or only how large it is ("5 minutes").
    ///   - style: How long the words are.
    ///   - host: The device, for its time zone and clock.
    public static func relativeTime(
        _ from: Date,
        _ locale: FrontendLocale,
        _ to: Date? = nil,
        _ includeTense: Bool = true,
        _ style: RelativeTimeStyle = .long,
        host: HostEnvironment = .current
    ) -> String {
        let diff = RelativeTimeUnitSelector.selectUnit(from: from, to: to ?? host.now(), locale: locale, host: host)
        let foundationLocale = Locale(identifier: locale.language)
        if includeTense {
            return IntlRelativeTimeFormat.format(diff.value, diff.unit, locale: foundationLocale, style: style)
        }
        return IntlRelativeTimeFormat.formatUnit(abs(diff.value), diff.unit, locale: foundationLocale, style: style)
    }
}
