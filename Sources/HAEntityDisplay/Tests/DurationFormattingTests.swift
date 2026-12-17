import Foundation
import HAEntityDisplay
import Testing

/// Ports `test/common/datetime/format_duration.test.ts`.
struct DurationFormattingTests {
    private static let locale = FrontendLocale(language: "en", timeFormat: .amPm)
    private var locale: FrontendLocale { Self.locale }

    @Test(arguments: [
        ("0.25", DurationUnit.minutes, "0m 15s"),
        ("0.5", .minutes, "0m 30s"),
        ("1", .minutes, "1m"),
        ("20", .minutes, "20m"),
        ("95.5", .minutes, "95m 30s"),
        ("0.25", .hours, "0h 15m"),
        ("0.5", .hours, "0h 30m"),
        ("1", .hours, "1h"),
        ("20", .hours, "20h"),
        ("95.5", .hours, "95h 30m"),
        ("0", .days, "0d"),
        ("0.4", .days, "0d 9h"),
        ("1", .days, "1d"),
        ("20", .days, "20d"),
        ("95.5", .days, "95d 12h"),
    ])
    func formatDurationWorks(duration: String, unit: DurationUnit, expected: String) throws {
        #expect(try DurationFormatting.formatDuration(locale, duration, unit) == expected)
    }

    @Test func formatDurationRoundsToThePrecisionFirst() throws {
        #expect(try DurationFormatting.formatDuration(locale, "95.75", .days, 0) == "96d")
        #expect(try DurationFormatting.formatDuration(locale, "95.75", .days, 2) == "95d 18h")
    }

    /// The frontend throws "Invalid duration unit" for a unit that is not one of the three. Here a
    /// unit that is not one of them cannot be made.
    @Test func thereIsNoInvalidDurationUnit() {
        #expect(DurationUnit(rawValue: "invalid_unit") == nil)
    }

    @Test func formatDurationLongFormatsLongDuration() throws {
        let duration = DurationData(days: 1, hours: 2, minutes: 3, seconds: 4)
        #expect(try DurationFormatting.formatDurationLong(locale, duration) == "1 day, 2 hours, 3 minutes, 4 seconds")
    }

    @Test func formatDurationNarrowFormatsNarrowDuration() throws {
        let duration = DurationData(days: 1, hours: 2, minutes: 3, seconds: 4)
        #expect(try DurationFormatting.formatDurationNarrow(locale, duration) == "1d 2h 3m 4s")
    }

    @Test func formatDurationNarrowOnlyFormatsUnitsThatArePresent() throws {
        #expect(try DurationFormatting.formatDurationNarrow(locale, DurationData(hours: 1, minutes: 30)) == "1h 30m")
        #expect(try DurationFormatting.formatDurationNarrow(locale, DurationData(seconds: 45)) == "45s")
    }

    @Test func formatDurationDigitalFormatsDigitalDuration() throws {
        let duration = DurationData(hours: 1, minutes: 2, seconds: 3)
        #expect(try DurationFormatting.formatDurationDigital(locale, duration) == "1:02:03")
    }

    @Test(arguments: [
        (DurationData(days: 1, hours: 2, minutes: 3, seconds: 4), "1 day 2:03:04"),
        (DurationData(days: 1), "1 day 0:00:00"),
        (DurationData(hours: 1), "1:00:00"),
        (DurationData(minutes: 1), "1:00"),
        (DurationData(seconds: 1), "1 second"),
        (DurationData(milliseconds: 1), "1 millisecond"),
    ])
    func formatNumericDurationFormatsNumericDuration(duration: DurationData, expected: String) {
        #expect(DurationFormatting.formatNumericDuration(locale, duration) == expected)
    }

    @Test func formatNumericDurationDoesNotFormatDurationWithZero() {
        let duration = DurationData(days: 0, hours: 0, minutes: 0, seconds: 0, milliseconds: 0)
        #expect(DurationFormatting.formatNumericDuration(locale, duration) == nil)
    }

    // MARK: - Matches Intl.DurationFormat

    // The frontend tests its fallback for browsers without `Intl.DurationFormat` against the real
    // one, on these durations. This package is built like that fallback, so the same durations are
    // checked against what WebKit's `Intl.DurationFormat` writes for them.

    private static let durations: [DurationData] = [
        DurationData(hours: 0, minutes: 0, seconds: 0),
        DurationData(seconds: 45),
        DurationData(hours: 1, minutes: 30),
        DurationData(days: 1, hours: 2, minutes: 3, seconds: 4),
        DurationData(hours: 0, minutes: 2, seconds: 3),
        DurationData(hours: 25, minutes: 0, seconds: 0),
        DurationData(hours: -1, minutes: -30, seconds: 0),
        DurationData(seconds: 1, milliseconds: 500),
        DurationData(milliseconds: 250),
        DurationData(days: 2, hours: 0, minutes: 0, seconds: 7),
        // Rejected by Intl.DurationFormat
        DurationData(hours: 1, minutes: -30),
        DurationData(seconds: 1.5),
        DurationData(hours: .nan, minutes: 5),
    ]

    private static let rangeError = "RangeError"

    private static func attempt(_ format: () throws -> String) -> String {
        (try? format()) ?? rangeError
    }

    private static let english: [[String]] = [
        ["", "", "00:00"],
        ["45 seconds", "45s", "00:45"],
        ["1 hour, 30 minutes", "1h 30m", "1:30:00"],
        ["1 day, 2 hours, 3 minutes, 4 seconds", "1d 2h 3m 4s", "1 day, 2:03:04"],
        ["2 minutes, 3 seconds", "2m 3s", "02:03"],
        ["25 hours", "25h", "25:00:00"],
        ["-1 hour, 30 minutes", "-1h 30m", "-1:30:00"],
        ["1 second, 500 milliseconds", "1s 500ms", "00:01.5"],
        ["250 milliseconds", "250ms", "00:00.25"],
        ["2 days, 7 seconds", "2d 7s", "2 days, 00:07"],
        [rangeError, rangeError, rangeError],
        [rangeError, rangeError, rangeError],
        [rangeError, rangeError, rangeError],
    ]

    @Test(arguments: Array(zip(durations, english)))
    func matchesIntlDurationFormatInEnglish(duration: DurationData, expected: [String]) {
        let locale = Self.locale
        #expect(Self.attempt { try DurationFormatting.formatDurationLong(locale, duration) } == expected[0])
        #expect(Self.attempt { try DurationFormatting.formatDurationNarrow(locale, duration) } == expected[1])
        #expect(Self.attempt { try DurationFormatting.formatDurationDigital(locale, duration) } == expected[2])
    }

    @Test(arguments: [
        ("0", ["0m", "0h", "0d"]),
        ("0.25", ["0m 15s", "0h 15m", "0d 6h"]),
        ("1", ["1m", "1h", "1d"]),
        ("95.5", ["95m 30s", "95h 30m", "95d 12h"]),
        ("-1", ["-1m", "-1h", "-1d"]),
        // A negative fraction splits into fields of both signs, which is refused.
        ("-0.5", [rangeError, rangeError, rangeError]),
        ("-1.25", [rangeError, rangeError, rangeError]),
    ])
    func formatDurationMatchesIntlDurationFormatInEnglish(value: String, expected: [String]) {
        let locale = Self.locale
        let formatted = [DurationUnit.minutes, .hours, .days].map { unit in
            Self.attempt { try DurationFormatting.formatDuration(locale, value, unit) }
        }
        #expect(formatted == expected)
    }

    @Test(arguments: [
        ("de", DurationData(hours: 1, minutes: 30), "1 Stunde und 30 Minuten", "1:30:00"),
        (
            "de",
            DurationData(days: 1, hours: 2, minutes: 3, seconds: 4),
            "1 Tag, 2 Stunden, 3 Minuten und 4 Sekunden",
            "1 Tg., 2:03:04"
        ),
        ("de", DurationData(seconds: 1, milliseconds: 500), "1 Sekunde und 500 Millisekunden", "00:01,5"),
        ("de", DurationData(hours: -1, minutes: -30, seconds: 0), "-1 Stunde und 30 Minuten", "-1:30:00"),
        ("nl", DurationData(hours: 1, minutes: 30), "1 uur en 30 minuten", "1:30:00"),
        (
            "nl",
            DurationData(days: 1, hours: 2, minutes: 3, seconds: 4),
            "1 dag, 2 uur, 3 minuten en 4 seconden",
            "1 dag, 2:03:04"
        ),
        ("nl", DurationData(days: 2, hours: 0, minutes: 0, seconds: 7), "2 dagen en 7 seconden", "2 dagen, 00:07"),
    ])
    func matchesIntlDurationFormatInGermanAndDutch(
        language: String,
        duration: DurationData,
        long: String,
        digital: String
    ) throws {
        let locale = FrontendLocale(language: language)
        #expect(try DurationFormatting.formatDurationLong(locale, duration) == long)
        #expect(try DurationFormatting.formatDurationDigital(locale, duration) == digital)
    }

    // MARK: - Not in the frontend's tests

    /// `Intl.DurationFormat` writes the fields it is given and carries nothing over.
    @Test func fieldsAreNotCarriedOver() throws {
        #expect(try DurationFormatting.formatDurationNarrow(locale, DurationData(minutes: 3, seconds: 75)) == "3m 75s")
        #expect(
            try DurationFormatting.formatDurationLong(locale, DurationData(hours: 95, minutes: 30)) ==
                "95 hours, 30 minutes"
        )
        #expect(try DurationFormatting.formatDurationDigital(locale, DurationData(minutes: 3, seconds: 75)) == "03:75")
    }

    /// Danish and Finnish write the time of a duration with periods, and Hebrew's "and" takes a
    /// hyphen before a number.
    @Test func separatorsFollowTheLanguage() throws {
        let duration = DurationData(hours: 1, minutes: 2, seconds: 3)
        #expect(try DurationFormatting.formatDurationDigital(FrontendLocale(language: "da"), duration) == "1.02.03")
        #expect(try DurationFormatting.formatDurationDigital(FrontendLocale(language: "fi"), duration) == "1.02.03")
        let hebrew = try DurationFormatting.formatDurationLong(
            FrontendLocale(language: "he"),
            DurationData(hours: 95, minutes: 30)
        )
        #expect(hebrew.contains("\u{05D5}-30"))
    }
}
