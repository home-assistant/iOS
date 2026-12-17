import Foundation
import HAEntityDisplay
import Testing

/// Ports `test/common/datetime/format_date_time.test.ts`.
struct DateTimeFormattingTests {
    /// `new Date(2017, 10, 18, 23, 12, 13, 400)`
    private let dateObj = TestFixtures.date(2017, 11, 18, 23, 12, 13, milliseconds: 400)
    private let config = TestFixtures.demoConfig
    private let host = HostEnvironment.test
    private let amPm = FrontendLocale(language: "en", timeFormat: .amPm)
    private let twentyFour = FrontendLocale(language: "en", timeFormat: .twentyFour)

    @Test func formatDateTimeFormatsEnglishDateTimes() {
        #expect(DateTimeFormatting.formatDateTime(dateObj, amPm, config, host: host) == "November 18, 2017 at 11:12 PM")
        #expect(
            DateTimeFormatting.formatDateTime(dateObj, twentyFour, config, host: host) == "November 18, 2017 at 23:12"
        )
    }

    /// The frontend compares against `Intl` with the browser's defaults, which for the English
    /// browser of its tests is this.
    @Test func formatDateTimeWithBrowserDefaultsFormatsDateTimesWithoutOptionalParams() {
        #expect(
            DateTimeFormatting.formatDateTimeWithBrowserDefaults(dateObj, host: host) ==
                "November 18, 2017 at 11:12 PM"
        )
    }

    @Test func formatDateTimeWithSecondsFormatsEnglishDateTimesWithSeconds() {
        #expect(
            DateTimeFormatting.formatDateTimeWithSeconds(dateObj, amPm, config, host: host) ==
                "November 18, 2017 at 11:12:13 PM"
        )
        #expect(
            DateTimeFormatting.formatDateTimeWithSeconds(dateObj, twentyFour, config, host: host) ==
                "November 18, 2017 at 23:12:13"
        )
    }

    /// The frontend's test expects "Nov 18, 11:12:13 PM", which is what Node's ICU data joins a
    /// medium date and a time with. The ICU data of Apple's systems, which WebKit formats with
    /// too, has "at" there in recent releases.
    @Test func formatShortDateTimeWithSecondsFormatsEnglishShortDateTimesWithSeconds() {
        let twelve = DateTimeFormatting.formatShortDateTimeWithSeconds(dateObj, amPm, config, host: host)
        let twentyFourHour = DateTimeFormatting.formatShortDateTimeWithSeconds(dateObj, twentyFour, config, host: host)
        withKnownIssue("Apple's ICU data joins a medium date and a time with \"at\"", isIntermittent: true) {
            #expect(twelve == "Nov 18, 11:12:13 PM")
            #expect(twentyFourHour == "Nov 18, 23:12:13")
        }
        #expect(["Nov 18, 11:12:13 PM", "Nov 18 at 11:12:13 PM"].contains(twelve))
        #expect(["Nov 18, 23:12:13", "Nov 18 at 23:12:13"].contains(twentyFourHour))
    }

    @Test func formatDateTimeNumericFormatsEnglishNumericDateTimes() {
        #expect(DateTimeFormatting.formatDateTimeNumeric(dateObj, amPm, config, host: host) == "11/18/2017, 11:12 PM")
        #expect(
            DateTimeFormatting
                .formatDateTimeNumeric(dateObj, twentyFour, config, host: host) == "11/18/2017, 23:12"
        )
    }

    // MARK: - Not in the frontend's tests

    @Test func formatShortDateTimeWithConditionalYearLeavesOutTheCurrentYear() {
        let sameYear = HostEnvironment.test(now: TestFixtures.date(2017, 12, 31))
        let nextYear = HostEnvironment.test(now: TestFixtures.date(2018, 1, 1))
        let withoutYear = DateTimeFormatting.formatShortDateTimeWithConditionalYear(
            dateObj,
            amPm,
            config,
            host: sameYear
        )
        let withYear = DateTimeFormatting.formatShortDateTimeWithConditionalYear(dateObj, amPm, config, host: nextYear)
        #expect(withoutYear == DateTimeFormatting.formatShortDateTime(dateObj, amPm, config, host: sameYear))
        #expect(withYear == DateTimeFormatting.formatShortDateTimeWithYear(dateObj, amPm, config, host: nextYear))
        #expect(!withoutYear.contains("2017"))
        #expect(withYear.contains("2017"))
    }
}
