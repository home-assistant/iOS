import Foundation
import HAEntityDisplay
import Testing

/// Ports `test/common/datetime/relative_time.test.ts`.
struct RelativeTimeFormattingTests {
    /// One case of the frontend's test: two moments, and how the first reads from the second, the
    /// second from the first, and either without a direction.
    struct Case: CustomTestStringConvertible {
        var name: String
        var date1: String
        var date2: String
        var past: String
        var future: String
        var withoutTense: String
        var firstWeekday: FrontendFirstWeekday = .language

        var testDescription: String { name }
    }

    private static let cases: [Case] = [
        Case(
            name: "33 second difference",
            date1: "2021-02-03T11:22:00+00:00",
            date2: "2021-02-03T11:22:33+00:00",
            past: "33 seconds ago",
            future: "in 33 seconds",
            withoutTense: "33 seconds"
        ),
        Case(
            name: "2 minute difference",
            date1: "2021-02-03T11:20:33+00:00",
            date2: "2021-02-03T11:22:33+00:00",
            past: "2 minutes ago",
            future: "in 2 minutes",
            withoutTense: "2 minutes"
        ),
        Case(
            name: "2 hour difference",
            date1: "2021-02-03T09:22:33+00:00",
            date2: "2021-02-03T11:22:33+00:00",
            past: "2 hours ago",
            future: "in 2 hours",
            withoutTense: "2 hours"
        ),
        Case(
            name: "23 hour difference during the same day",
            date1: "2021-02-01T00:22:33+00:00",
            date2: "2021-02-01T23:22:33+00:00",
            past: "23 hours ago",
            future: "in 23 hours",
            withoutTense: "23 hours"
        ),
        Case(
            name: "23 hour difference during different days",
            date1: "2021-02-01T11:22:33+00:00",
            date2: "2021-02-02T10:22:33+00:00",
            past: "yesterday",
            future: "tomorrow",
            withoutTense: "1 day"
        ),
        Case(
            name: "33 hour difference during three days",
            date1: "2021-02-01T21:22:33+00:00",
            date2: "2021-02-03T06:22:33+00:00",
            past: "2 days ago",
            future: "in 2 days",
            withoutTense: "2 days"
        ),
        Case(
            name: "5 day difference Sunday to Friday with Sunday as first day of the week",
            date1: "2021-01-31T20:22:33+00:00",
            date2: "2021-02-05T21:22:33+00:00",
            past: "5 days ago",
            future: "in 5 days",
            withoutTense: "5 days"
        ),
        Case(
            name: "5 day difference Sunday to Friday with Monday as first day of the week",
            date1: "2021-01-31T20:22:33+00:00",
            date2: "2021-02-05T21:22:33+00:00",
            past: "last week",
            future: "next week",
            withoutTense: "1 week",
            firstWeekday: .monday
        ),
        Case(
            name: "5 day difference Tuesday to Sunday with Sunday as first day of the week",
            date1: "2021-02-02T20:22:33+00:00",
            date2: "2021-02-07T21:22:33+00:00",
            past: "last week",
            future: "next week",
            withoutTense: "1 week"
        ),
        Case(
            name: "5 day difference Tuesday to Sunday with Monday as first day of the week",
            date1: "2021-02-02T20:22:33+00:00",
            date2: "2021-02-07T21:22:33+00:00",
            past: "5 days ago",
            future: "in 5 days",
            withoutTense: "5 days",
            firstWeekday: .monday
        ),
        Case(
            name: "11 day difference during three weeks",
            date1: "2021-02-05T20:22:33+00:00",
            date2: "2021-02-16T21:22:33+00:00",
            past: "2 weeks ago",
            future: "in 2 weeks",
            withoutTense: "2 weeks"
        ),
        Case(
            name: "30 day difference during the same month",
            date1: "2021-03-01T20:22:33+00:00",
            date2: "2021-03-31T21:22:33+00:00",
            past: "4 weeks ago",
            future: "in 4 weeks",
            withoutTense: "4 weeks"
        ),
        Case(
            name: "30 day difference during different months",
            date1: "2021-02-05T20:22:33+00:00",
            date2: "2021-03-07T21:22:33+00:00",
            past: "last month",
            future: "next month",
            withoutTense: "1 month"
        ),
        Case(
            name: "11 month difference during same year",
            date1: "2021-01-05T20:22:33+00:00",
            date2: "2021-12-05T21:22:33+00:00",
            past: "11 months ago",
            future: "in 11 months",
            withoutTense: "11 months"
        ),
        Case(
            name: "11 month difference during different years",
            date1: "2021-02-05T20:22:33+00:00",
            date2: "2022-01-05T21:22:33+00:00",
            past: "last year",
            future: "next year",
            withoutTense: "1 year"
        ),
    ]

    private let host = HostEnvironment.test

    @Test func noTimeDifference() {
        let locale = FrontendLocale(language: "en")
        let now = Date()
        // returns now with tense
        #expect(RelativeTimeFormatting.relativeTime(now, locale, now, host: host) == "now")
        // returns 0 seconds without tense
        #expect(RelativeTimeFormatting.relativeTime(now, locale, now, false, host: host) == "0 seconds")
    }

    @Test(arguments: cases)
    func relativeTime(_ testCase: Case) {
        let locale = FrontendLocale(language: "en", firstWeekday: testCase.firstWeekday)
        let date1 = TestFixtures.date(iso: testCase.date1)
        let date2 = TestFixtures.date(iso: testCase.date2)

        // past tense
        #expect(RelativeTimeFormatting.relativeTime(date1, locale, date2, host: host) == testCase.past)
        // future tense
        #expect(RelativeTimeFormatting.relativeTime(date2, locale, date1, host: host) == testCase.future)
        // without tense
        #expect(RelativeTimeFormatting.relativeTime(date1, locale, date2, false, host: host) == testCase.withoutTense)
        #expect(RelativeTimeFormatting.relativeTime(date2, locale, date1, false, host: host) == testCase.withoutTense)
    }

    // MARK: - Not in the frontend's tests

    @Test func theMomentItIsDescribedFromDefaultsToNow() {
        let now = TestFixtures.date(iso: "2026-01-01T12:00:00+00:00")
        let host = HostEnvironment.test(now: now)
        let locale = FrontendLocale(language: "en")
        #expect(
            RelativeTimeFormatting.relativeTime(
                TestFixtures.date(iso: "2020-01-01T12:00:00+00:00"),
                locale,
                host: host
            ) ==
                "6 years ago"
        )
    }

    @Test func stylesShortenTheWords() {
        let locale = FrontendLocale(language: "en")
        let date1 = TestFixtures.date(iso: "2021-02-03T11:20:33+00:00")
        let date2 = TestFixtures.date(iso: "2021-02-03T11:22:33+00:00")
        #expect(RelativeTimeFormatting.relativeTime(date1, locale, date2, true, .short, host: host) == "2 min. ago")
        #expect(RelativeTimeFormatting.relativeTime(date1, locale, date2, false, .short, host: host) == "2 min")
        #expect(RelativeTimeFormatting.relativeTime(date1, locale, date2, false, .narrow, host: host) == "2m")
    }

    /// Days are counted on the calendar of the device's time zone: one hour apart can be
    /// "yesterday" in one zone and not in another.
    @Test func daysAreCountedInTheDevicesTimeZone() {
        let locale = FrontendLocale(language: "en")
        let from = TestFixtures.date(iso: "2021-02-01T00:30:00+00:00")
        let to = TestFixtures.date(iso: "2021-02-01T23:30:00+00:00")
        // The same day in UTC, two different days in Tokyo.
        #expect(RelativeTimeFormatting.relativeTime(from, locale, to, host: .test(now: to)) == "23 hours ago")
        #expect(
            RelativeTimeFormatting.relativeTime(from, locale, to, host: .test(now: to, timeZone: "Asia/Tokyo")) ==
                "yesterday"
        )
    }

    @Test func otherLanguages() {
        let date1 = TestFixtures.date(iso: "2021-02-01T11:22:33+00:00")
        let date2 = TestFixtures.date(iso: "2021-02-02T10:22:33+00:00")
        #expect(
            RelativeTimeFormatting
                .relativeTime(date1, FrontendLocale(language: "de"), date2, host: host) == "gestern"
        )
        #expect(RelativeTimeFormatting.relativeTime(date1, FrontendLocale(language: "fr"), date2, host: host) == "hier")
        #expect(
            RelativeTimeFormatting.relativeTime(date1, FrontendLocale(language: "nl"), date2, false, host: host) ==
                "1 dag"
        )
    }
}
