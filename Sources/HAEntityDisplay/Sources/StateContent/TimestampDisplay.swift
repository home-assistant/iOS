import Foundation

/// A port of what the frontend's `hui-timestamp-display` element
/// (`src/panels/lovelace/components/hui-timestamp-display.ts`) writes, without the element.
public enum TimestampDisplay {
    /// The text of a moment in time in a rendering format, as of the host's current time.
    public static func text(
        _ timestamp: StateContentTimestamp,
        _ localize: FrontendLocalization,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment = .current
    ) -> String {
        guard let ts = timestamp.date else {
            return localize.string(.timestampInvalid)
        }

        let style = timestamp.format.style
        switch timestamp.format.type {
        case .relative, .total:
            let relativeStyle: RelativeTimeStyle = style == .short ? .short : .long
            let relative = timestamp.format.type == .relative
                ? RelativeTimeFormatting.relativeTime(ts, locale, nil, true, relativeStyle, host: host)
                : RelativeTimeFormatting.relativeTime(host.now(), locale, ts, false, relativeStyle, host: host)
            return timestamp.capitalize ? relative.capitalizingFirstLetter() : relative
        case .date:
            return style == .short
                ? DateFormatting.formatDateNumeric(ts, locale, config, host: host)
                : DateFormatting.formatDate(ts, locale, config, host: host)
        case .datetime:
            return style == .short
                ? DateTimeFormatting.formatDateTimeNumeric(ts, locale, config, host: host)
                : DateTimeFormatting.formatDateTime(ts, locale, config, host: host)
        case .time:
            return style == .long
                ? TimeFormatting.formatTimeWithSeconds(ts, locale, config, host: host)
                : TimeFormatting.formatTime(ts, locale, config, host: host)
        case .unknown:
            return localize.string(.timestampInvalidFormat)
        }
    }
}
