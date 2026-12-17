import Foundation
import HAEntityDisplay
import Testing

/// Ports `test/common/datetime/format_time.test.ts` and `use_am_pm.test.ts`.
struct TimeFormattingTests {
    /// `new Date(2017, 10, 18, 23, 12, 13, 400)`
    private let dateObj = TestFixtures.date(2017, 11, 18, 23, 12, 13, milliseconds: 400)
    private let config = TestFixtures.demoConfig
    private let host = HostEnvironment.test
    private let amPm = FrontendLocale(language: "en", timeFormat: .amPm)
    private let twentyFour = FrontendLocale(language: "en", timeFormat: .twentyFour)

    @Test func formatTimeFormatsEnglishTimes() {
        #expect(TimeFormatting.formatTime(dateObj, amPm, config, host: host) == "11:12 PM")
        #expect(TimeFormatting.formatTime(dateObj, twentyFour, config, host: host) == "23:12")
    }

    @Test func formatTimeWithSecondsFormatsEnglishTimesWithSeconds() {
        #expect(TimeFormatting.formatTimeWithSeconds(dateObj, amPm, config, host: host) == "11:12:13 PM")
        #expect(TimeFormatting.formatTimeWithSeconds(dateObj, twentyFour, config, host: host) == "23:12:13")
    }

    @Test func formatTimeWithMillisecondsFormatsEnglishTimesWithMilliseconds() {
        #expect(TimeFormatting.formatTimeWithMilliseconds(dateObj, amPm, config, host: host) == "11:12:13.400 PM")
        #expect(TimeFormatting.formatTimeWithMilliseconds(dateObj, twentyFour, config, host: host) == "23:12:13.400")
    }

    @Test func formatTimeWithMillisecondsUsesTheLocaleDecimalSeparator() {
        let french = FrontendLocale(language: "fr", timeFormat: .twentyFour)
        #expect(TimeFormatting.formatTimeWithMilliseconds(dateObj, french, config, host: host) == "23:12:13,400")
    }

    @Test func formatTimeWeekdayFormatsEnglishTimes() {
        #expect(TimeFormatting.formatTimeWeekday(dateObj, amPm, config, host: host) == "Saturday 11:12 PM")
        #expect(TimeFormatting.formatTimeWeekday(dateObj, twentyFour, config, host: host) == "Saturday 23:12")
    }

    @Test func formatTime24hFormatsEnglishTimesIn24hFormat() {
        #expect(TimeFormatting.formatTime24h(dateObj, twentyFour, config, host: host) == "23:12")
    }

    // MARK: - useAmPm

    @Test func useAmPmIsTrueForAmPmFormat() {
        #expect(TimeFormatting.useAmPm(FrontendLocale(language: "", timeFormat: .amPm), host: host))
    }

    @Test func useAmPmIsFalseFor24HourFormat() {
        #expect(!TimeFormatting.useAmPm(FrontendLocale(language: "", timeFormat: .twentyFour), host: host))
    }

    @Test func useAmPmIsTrueForLanguageFormatWith12HourClock() {
        #expect(TimeFormatting.useAmPm(FrontendLocale(language: "en-US", timeFormat: .language), host: host))
    }

    @Test func useAmPmIsFalseForLanguageFormatWith24HourClock() {
        #expect(!TimeFormatting.useAmPm(FrontendLocale(language: "fr-FR", timeFormat: .language), host: host))
    }

    // MARK: - Not in the frontend's tests

    @Test func useAmPmFollowsTheDeviceForTheSystemFormat() {
        let locale = FrontendLocale(language: "en", timeFormat: .system)
        #expect(TimeFormatting.useAmPm(locale, host: .test(now: Date(), locale: "en-US")))
        #expect(!TimeFormatting.useAmPm(locale, host: .test(now: Date(), locale: "de-DE")))
    }

    @Test func useAmPmIsFalseForAFormatTheFrontendHasNoCaseFor() {
        #expect(!TimeFormatting.useAmPm(FrontendLocale(language: "en", timeFormat: .unknown), host: host))
    }

    /// Browsers write a plain space before AM and PM, where ICU's data has a narrow no-break space.
    @Test func timesHaveAPlainSpaceBeforeTheDayPeriod() {
        let time = TimeFormatting.formatTime(dateObj, amPm, config, host: host)
        #expect(time.unicodeScalars.map(\.value) == Array("11:12 PM".unicodeScalars.map(\.value)))
        #expect(!time.unicodeScalars.contains("\u{202F}"))
    }

    /// What browsers write for an hour before ten on a 24 hour clock depends on the language:
    /// English keeps two digits, a language that tells time on 24 hours has one.
    @Test(arguments: [("en", "09:05"), ("en-GB", "9:05"), ("de", "9:05"), ("fr", "9:05"), ("nl", "9:05")])
    func formatTimeOn24HourClockBeforeTen(language: String, expected: String) {
        let morning = TestFixtures.date(2017, 11, 18, 9, 5)
        let locale = FrontendLocale(language: language, timeFormat: .twentyFour)
        #expect(TimeFormatting.formatTime(morning, locale, config, host: host) == expected)
        // With seconds the frontend asks for two digits, in every language.
        #expect(TimeFormatting.formatTimeWithSeconds(morning, locale, config, host: host).hasPrefix("09"))
    }

    @Test func formatTimeUsesTheServerTimeZoneWhenTheProfileSaysSo() {
        let server = FrontendLocale(language: "en", timeFormat: .amPm, timeZone: .server)
        // 23:12 UTC is 15:12 in Los Angeles in November.
        #expect(TimeFormatting.formatTime(dateObj, server, config, host: host) == "3:12 PM")
    }
}
