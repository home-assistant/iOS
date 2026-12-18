#if !os(watchOS)
import Foundation
import HADesignSystem
import Testing

/// The words ``HARelativeTime`` draws, measured against a `now` it is given rather than the clock.
struct HARelativeTimeTests {
    /// 2026-08-29 09:41:07 UTC.
    private static let now = Date(timeIntervalSince1970: 1_787_996_467)
    private static let english = Locale(identifier: "en_US")

    @Test(arguments: [
        (-60.0, "1 minute ago"),
        (-3600.0, "1 hour ago"),
        (-86400.0 * 3, "3 days ago"),
        (3600.0, "in 1 hour"),
    ])
    func aDistanceIsSaidInWords(offset: TimeInterval, expected: String) {
        let date = Self.now.addingTimeInterval(offset)
        #expect(HARelativeTime.text(for: date, relativeTo: Self.now, locale: Self.english) == expected)
    }

    /// What has a name is called by it, as `Intl.RelativeTimeFormat` does with `numeric: "auto"`.
    @Test func namedDistancesUseTheirNames() {
        #expect(HARelativeTime.text(for: Self.now, relativeTo: Self.now, locale: Self.english) == "now")
        let yesterday = Self.now.addingTimeInterval(-86400)
        #expect(HARelativeTime.text(for: yesterday, relativeTo: Self.now, locale: Self.english) == "yesterday")
    }

    @Test func theShortStyleAbbreviates() {
        let date = Self.now.addingTimeInterval(-3 * 3600)
        let text = HARelativeTime.text(for: date, relativeTo: Self.now, locale: Self.english, style: .short)
        #expect(text == "3 hr. ago")
    }

    @Test func theWordsFollowTheLocale() {
        let date = Self.now.addingTimeInterval(-3600)
        let german = Locale(identifier: "de_DE")
        #expect(HARelativeTime.text(for: date, relativeTo: Self.now, locale: german) == "vor 1 Stunde")
    }

    /// A change that arrived after `now` was read happened now, not in a few seconds.
    @Test func aChangeIsNeverInTheFuture() {
        let later = Self.now.addingTimeInterval(5)
        #expect(HARelativeTime.text(forChangeAt: later, relativeTo: Self.now, locale: Self.english) == "now")
        let earlier = Self.now.addingTimeInterval(-120)
        #expect(
            HARelativeTime.text(forChangeAt: earlier, relativeTo: Self.now, locale: Self.english) == "2 minutes ago"
        )
    }
}
#endif
