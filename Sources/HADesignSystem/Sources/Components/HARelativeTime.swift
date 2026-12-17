#if !os(watchOS)
import SwiftUI

/// How long ago something happened, in words — "5 minutes ago". The SwiftUI counterpart of the
/// frontend's `ha-relative-time`.
///
/// Both instants are parameters: `date` and the `now` it is measured against. A component that read
/// the clock itself would render differently on every pass, and the caller usually has a `now` from
/// its own refresh anyway.
public struct HARelativeTime: View {
    /// How much the wording is abbreviated, mirroring `RelativeDateTimeFormatter`'s styles.
    public enum Style: Sendable {
        case full
        case short

        var formatterStyle: RelativeDateTimeFormatter.UnitsStyle {
            switch self {
            case .full: .full
            case .short: .short
            }
        }
    }

    @Environment(\.locale) private var locale
    private let date: Date
    private let now: Date
    private let style: Style

    public init(date: Date, now: Date, style: Style = .full) {
        self.date = date
        self.now = now
        self.style = style
    }

    /// The words for `date` as seen from `now`.
    ///
    /// `Date.RelativeFormatStyle` always measures against the current instant, so the reference date
    /// goes through `RelativeDateTimeFormatter`, which takes one. It names what has a name, as the
    /// frontend's `Intl.RelativeTimeFormat` does with `numeric: "auto"`: "now" and "yesterday"
    /// rather than "in 0 seconds" and "1 day ago".
    public static func text(for date: Date, relativeTo now: Date, locale: Locale, style: Style = .full) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        formatter.unitsStyle = style.formatterStyle
        formatter.dateTimeStyle = .named
        return formatter.localizedString(for: date, relativeTo: now)
    }

    /// When something last changed, as seen from `now`. A change that came in after `now` was
    /// read, which a view refreshed on a timer sees all the time, happened now rather than in a
    /// few seconds.
    public static func text(forChangeAt date: Date, relativeTo now: Date, locale: Locale) -> String {
        text(for: min(date, now), relativeTo: now, locale: locale)
    }

    public var body: some View {
        Text(Self.text(for: date, relativeTo: now, locale: locale, style: style))
    }
}

/// 2026-08-29 09:41:07 UTC, the same instant the clock card pins.
private let sampleNow = Date(timeIntervalSince1970: 1_787_996_467)

#Preview {
    VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
        HARelativeTime(date: sampleNow.addingTimeInterval(-60), now: sampleNow)
        HARelativeTime(date: sampleNow.addingTimeInterval(-3600), now: sampleNow)
        HARelativeTime(date: sampleNow.addingTimeInterval(-86400 * 3), now: sampleNow)
        HARelativeTime(date: sampleNow.addingTimeInterval(3600), now: sampleNow)
        HARelativeTime(date: sampleNow.addingTimeInterval(-3600), now: sampleNow, style: .short)
    }
    .padding()
}

extension HARelativeTime: FrontendComponent {
    public static var frontendComponentName: String { "ha-relative-time" }
    public static var frontendComponentVersion: String { "2026-08-28" }
}

#endif
