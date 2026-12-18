import Foundation
import HAEntityDisplay
import Testing

/// Ports `test/common/datetime/format_date.test.ts`.
struct DateFormattingTests {
    /// `new Date(2017, 10, 18, 11, 12, 13, 1400)`
    private let dateObj = TestFixtures.date(2017, 11, 18, 11, 12, 13, milliseconds: 1400)
    private let config = TestFixtures.demoConfig
    private let host = HostEnvironment.test
    private let english = FrontendLocale(language: "en")

    private func locale(_ language: String = "en", dateFormat: FrontendDateFormat = .language) -> FrontendLocale {
        FrontendLocale(language: language, dateFormat: dateFormat)
    }

    @Test func formatISODateOnlyFormatsDatePartsAsISORegardlessOfLocaleOutputOrder() {
        let serverLocale = FrontendLocale(language: "en", timeZone: .server)
        #expect(
            DateFormatting.formatISODateOnly(
                TestFixtures.date(iso: "2026-11-15T00:00:00Z"),
                serverLocale,
                config,
                host: host
            ) == "2026-11-14"
        )
    }

    @Test func formatDateFormatsEnglishDates() {
        #expect(DateFormatting.formatDate(dateObj, english, config, host: host) == "November 18, 2017")
    }

    @Test func formatDateWeekdayDayFormatsWeekdayAndDay() {
        #expect(DateFormatting.formatDateWeekdayDay(dateObj, english, config, host: host) == "Saturday, November 18")
    }

    @Test func formatDateShortFormatsShortDate() {
        #expect(DateFormatting.formatDateShort(dateObj, english, config, host: host) == "Nov 18, 2017")
    }

    @Test func formatDateNumericFormatsNumericDate() {
        #expect(DateFormatting.formatDateNumeric(dateObj, locale("de"), config, host: host) == "18.11.2017")
    }

    @Test(arguments: [
        (FrontendDateFormat.dmy, "18/11/2017"),
        (FrontendDateFormat.mdy, "11/18/2017"),
        (FrontendDateFormat.ymd, "2017/11/18"),
    ])
    func formatDateNumericFormatsNumericDateInChosenOrder(dateFormat: FrontendDateFormat, expected: String) {
        #expect(
            DateFormatting.formatDateNumeric(dateObj, locale(dateFormat: dateFormat), config, host: host) == expected
        )
    }

    @Test func formatDateVeryShortFormatsVeryShortDate() {
        #expect(DateFormatting.formatDateVeryShort(dateObj, english, config, host: host) == "Nov 18")
    }

    @Test func formatDateMonthYearFormatsMonthAndYear() {
        #expect(DateFormatting.formatDateMonthYear(dateObj, english, config, host: host) == "November 2017")
    }

    @Test func formatDateMonthFormatsMonth() {
        #expect(DateFormatting.formatDateMonth(dateObj, english, config, host: host) == "November")
    }

    @Test func formatDateYearFormatsYear() {
        #expect(DateFormatting.formatDateYear(dateObj, english, config, host: host) == "2017")
    }

    @Test func formatDateWeekdayFormatsWeekday() {
        #expect(DateFormatting.formatDateWeekday(dateObj, english, config, host: host) == "Saturday")
    }

    @Test func formatDateWeekdayShortFormatsShortWeekday() {
        #expect(DateFormatting.formatDateWeekdayShort(dateObj, english, config, host: host) == "Sat")
    }

    @Test func formatDateMonthShortFormatsShortMonth() {
        #expect(DateFormatting.formatDateMonthShort(dateObj, english, config, host: host) == "Nov")
        #expect(DateFormatting.formatDateMonthShort(dateObj, locale("de"), config, host: host) == "Nov")
    }

    @Test func formatDateWeekdayVeryShortDateFormatsWeekdayMonthAndDay() {
        #expect(DateFormatting.formatDateWeekdayVeryShortDate(dateObj, english, config, host: host) == "Sat, Nov 18")
    }

    @Test func formatDateWeekdayShortDateAddsTheYear() {
        #expect(
            DateFormatting.formatDateWeekdayShortDate(dateObj, english, config, host: host) == "Sat, Nov 18, 2017"
        )
    }

    // MARK: - formatCallyMonthYear

    // How cally hands out a calendar day: a Date anchored to UTC midnight
    private let julyFirst = TestFixtures.date(2026, 7, 1)
    private let januaryFirst = TestFixtures.date(2026, 1, 1)

    // demoConfig.time_zone is America/Los_Angeles, so this resolves to a
    // negative UTC offset whatever zone the tests run in
    private let serverLocale = FrontendLocale(language: "en", timeZone: .server)

    @Test func formatCallyMonthYearFormatsInUTCRatherThanTheResolvedTimeZone() {
        // A time zone aware formatter reads UTC midnight on the 1st as the
        // previous month, which desyncs the header from the calendar grid
        #expect(DateFormatting.formatDateMonthYear(julyFirst, serverLocale, config, host: host) == "June 2026")
        #expect(DateFormatting.formatCallyMonthYear(julyFirst, serverLocale) == "July 2026")
    }

    @Test func formatCallyMonthYearKeepsTheYearOnAJanuaryPage() {
        #expect(DateFormatting.formatDateMonthYear(januaryFirst, serverLocale, config, host: host) == "December 2025")
        #expect(DateFormatting.formatCallyMonthYear(januaryFirst, serverLocale) == "January 2026")
    }

    @Test func formatCallyMonthYearOrdersMonthAndYearByLocale() {
        let japanese = FrontendLocale(language: "ja", timeZone: .server)
        #expect(DateFormatting.formatCallyMonthYear(julyFirst, japanese) == "2026年7月")
    }

    // MARK: - Not in the frontend's tests

    @Test func formatDateNumericKeepsTheLanguagesOwnSeparatorsAndEnding() {
        #expect(
            DateFormatting
                .formatDateNumeric(dateObj, locale("hu", dateFormat: .dmy), config, host: host) == "18. 11. 2017."
        )
        #expect(
            DateFormatting
                .formatDateNumeric(dateObj, locale("de", dateFormat: .ymd), config, host: host) == "2017.11.18"
        )
        // Bulgarian's "year" abbreviation is dropped after a day.
        #expect(
            DateFormatting
                .formatDateNumeric(dateObj, locale("bg", dateFormat: .ymd), config, host: host) == "2017.11.18"
        )
        #expect(
            DateFormatting
                .formatDateNumeric(dateObj, locale("bg", dateFormat: .dmy), config, host: host) == "18.11.2017 г."
        )
    }

    @Test func formatDateNumericFollowsTheDeviceForTheSystemFormat() {
        let german = HostEnvironment.test(now: Date(), locale: "de-DE")
        #expect(
            DateFormatting.formatDateNumeric(dateObj, locale(dateFormat: .system), config, host: german) == "18.11.2017"
        )
    }

    @Test func formatCallyDateRangeJoinsTwoISODates() {
        #expect(
            DateFormatting.formatCallyDateRange(
                TestFixtures.date(2026, 8, 10, 12),
                TestFixtures.date(2026, 8, 15, 12),
                english,
                config,
                host: host
            ) == "2026-08-10/2026-08-15"
        )
    }
}
