import Foundation
@testable import HAEntityDisplay
import Testing

/// Ports the frontend's tests of the small helpers the display code reaches:
/// `resolve-time-zone.test.ts`, `seconds_to_duration.test.ts`, `duration_to_seconds.test.ts`,
/// `timer_time_remaining.test.ts`, the `computeDisplayTimer` cases of `test/data/timer.test.ts`,
/// `first_weekday.test.ts`, `is_date.test.ts`, `is_timestamp.test.ts` and
/// `capitalize-first-letter.test.ts`.
struct SmallPortsTests {
    // MARK: - resolve-time-zone

    @Test func resolveTimeZone() {
        let host = HostEnvironment.test(now: Date(), timeZone: "Europe/Amsterdam")
        let serverTimeZone = "Vienna/Austria"
        #expect(TimeZoneResolution.localTimeZone(host: host) == "Europe/Amsterdam")
        #expect(TimeZoneResolution.resolveTimeZone(.local, serverTimeZone, host: host) == "Europe/Amsterdam")
        #expect(TimeZoneResolution.resolveTimeZone(.server, serverTimeZone, host: host) == serverTimeZone)
        // A value the frontend has no case for is not `local`, so it is the server's.
        #expect(TimeZoneResolution.resolveTimeZone(.unknown, serverTimeZone, host: host) == serverTimeZone)
    }

    // MARK: - seconds_to_duration

    @Test(arguments: [
        (0.0, nil),
        (65, "1:05"),
        (3665, "1:01:05"),
        (39665, "11:01:05"),
        (932_093, "258:54:53"),
        (59, "59"),
        (3600, "1:00:00"),
        (3660, "1:01:00"),
        (60, "1:00"),
        (61, "1:01"),
    ] as [(Double, String?)])
    func secondsToDuration(seconds: Double, expected: String?) {
        #expect(DurationConversion.secondsToDuration(seconds) == expected)
    }

    // MARK: - duration_to_seconds

    @Test func durationToSeconds() {
        #expect(DurationConversion.durationToSeconds("0:01:05") == 65)
        #expect(DurationConversion.durationToSeconds("11:01:05") == 39665)
        #expect(DurationConversion.durationToSeconds("1:05").isNaN)
    }

    @Test func durationDataToSecondsSumsAllDurationFields() {
        let duration = DurationData(days: 1, hours: 2, minutes: 3, seconds: 4, milliseconds: 500)
        #expect(DurationConversion.durationDataToSeconds(duration) == 93784.5)
    }

    @Test func durationDataToSecondsTreatsMissingFieldsAsZero() {
        #expect(DurationConversion.durationDataToSeconds(DurationData()) == 0)
        #expect(DurationConversion.durationDataToSeconds(DurationData(hours: 6)) == 21600)
    }

    // MARK: - timer

    @Test func timerTimeRemainingWorksWithIdleTimers() {
        let timer = DisplayEntity(entityId: "timer.test", state: "idle", attributes: ["remaining": "0:01:05"])
        #expect(TimerDisplay.timerTimeRemaining(timer, host: .test) == 65)
    }

    @Test func timerTimeRemainingWorksWithPausedTimers() {
        let timer = DisplayEntity(entityId: "timer.test", state: "paused", attributes: ["remaining": "0:01:05"])
        #expect(TimerDisplay.timerTimeRemaining(timer, host: .test) == 65)
    }

    @Test func timerTimeRemainingWorksWithActiveTimers() {
        let host = HostEnvironment.test(now: TestFixtures.date(iso: "2018-01-17T16:15:30Z"))
        let timer = DisplayEntity(
            entityId: "timer.test",
            state: "active",
            attributes: ["remaining": "0:01:05", "finishes_at": "2018-01-17T16:16:17+00:00"]
        )
        #expect(TimerDisplay.timerTimeRemaining(timer, host: host) == 47)
    }

    @Test func timerTimeRemainingIsNothingWithoutARemainingAttribute() {
        let timer = DisplayEntity(entityId: "timer.test", state: "idle")
        #expect(TimerDisplay.timerTimeRemaining(timer, host: .test) == nil)
    }

    private func formatEntityState(_ stateObj: DisplayEntity) -> String {
        switch stateObj.state {
        case "idle": return "Idle"
        case "paused": return "Paused"
        default: return "Active"
        }
    }

    @Test(arguments: [
        // shows the formatted state when idle
        ("idle", nil, "Idle"),
        // shows the formatted state when the remaining time is zero
        ("active", 0, "Active"),
        // shows the remaining time when active
        ("active", 90, "1:30"),
        // appends the formatted state when paused
        ("paused", 90, "1:30 (Paused)"),
    ] as [(String, Double?, String)])
    func computeDisplayTimer(state: String, timeRemaining: Double?, expected: String) {
        let timer = DisplayEntity(entityId: "timer.test", state: state)
        #expect(TimerDisplay.computeDisplayTimer(formatEntityState, timer, timeRemaining) == expected)
    }

    @Test func computeDisplayTimerWithNothingLeftToCount() {
        let timer = DisplayEntity(entityId: "timer.test", state: "active")
        #expect(TimerDisplay.computeDisplayTimer(formatEntityState, timer, nil) == "0")
        #expect(TimerDisplay.computeDisplayTimer(formatEntityState, timer, .nan) == "0")
        #expect(TimerDisplay.computeDisplayTimer(formatEntityState, timer, 0.4) == "0")
    }

    // MARK: - first_weekday

    @Test func firstWeekdayFollowsTheLanguage() {
        let locale = FrontendLocale(language: "en-US", firstWeekday: .language)
        #expect(FirstWeekdayResolution.firstWeekday(locale) == .sunday)
        #expect(FirstWeekdayResolution.firstWeekdayIndex(locale) == 0)
        #expect(FirstWeekdayResolution.firstWeekdayIndex(FrontendLocale(language: "de")) == 1)
        #expect(FirstWeekdayResolution.firstWeekdayIndex(FrontendLocale(language: "en-GB")) == 1)
    }

    /// What `new Intl.Locale(language).getWeekInfo().firstDay % 7` answers in WebKit.
    @Test(arguments: [
        ("en", 0), ("en-GB", 1), ("de", 1), ("fr", 1), ("he", 0), ("ar", 6), ("pt-BR", 0), ("fa", 6), ("hi", 0),
        ("ja", 0), ("nl", 1), ("es-419", 1),
    ])
    func firstWeekdayOfALanguage(language: String, index: Int) {
        #expect(FirstWeekdayResolution.firstWeekdayIndex(FrontendLocale(language: language)) == index)
    }

    @Test func firstWeekdayIsTheOneSpecified() {
        let mondayLocale = FrontendLocale(language: "en-US", firstWeekday: .monday)
        #expect(FirstWeekdayResolution.firstWeekday(mondayLocale) == .monday)
        #expect(FirstWeekdayResolution.firstWeekdayIndex(mondayLocale) == 1)
        #expect(FirstWeekdayResolution.firstWeekdayIndex(FrontendLocale(language: "en", firstWeekday: .saturday)) == 6)
    }

    @Test func firstWeekdayIsMondayWhenNotValid() {
        let locale = FrontendLocale(language: "en-US", firstWeekday: FrontendFirstWeekday(serverValue: "invalid"))
        #expect(FirstWeekdayResolution.firstWeekdayIndex(locale) == 1)
    }

    // MARK: - is_date

    @Test func isDate() {
        #expect(!DateStringPattern.isDate("ABC"))
        #expect(DateStringPattern.isDate("2021-02-03", allowCharsAfterDate: false))
        #expect(DateStringPattern.isDate("2021-02-03", allowCharsAfterDate: true))
        #expect(DateStringPattern.isDate("2021-05-25T19:23:52+00:00", allowCharsAfterDate: true))
        #expect(!DateStringPattern.isDate("2021-05-25T19:23:52+00:00", allowCharsAfterDate: false))
    }

    // MARK: - is_timestamp

    @Test(arguments: [
        "2021-06-15T08:30:00Z",
        "2021-06-15 08:30:00",
        "2021-06-15T08:30",
        "2021-12-31T23:59:59",
        "2021-06-15T08:30:00.123+02:00",
        "2021-06-15T24:00",
    ])
    func isTimestampAcceptsValidTimestamps(input: String) {
        #expect(DateStringPattern.isTimestamp(input))
    }

    @Test(arguments: [
        "not a date",
        "2021/06/15T08:30",
        "2021-13-01T00:00",
        "2021-00-01T00:00",
        "2021-06-32T00:00",
        "2021-06-15T25:00",
        // does not allow a leading plus or minus
        "+2021-06-15T08:30",
        "-2021-06-15T08:30",
        // requires a time component after the date
        "2021-06-15",
        // rejects week-number dates
        "2021-W24-2T08:30",
        // rejects a year on its own
        "2021",
    ])
    func isTimestampRejectsNonTimestamps(input: String) {
        #expect(!DateStringPattern.isTimestamp(input))
    }

    // MARK: - capitalize-first-letter

    @Test func capitalizeFirstLetterUppercasesTheFirstLetter() {
        #expect("living room".capitalizingFirstLetter() == "Living room")
        #expect("école".capitalizingFirstLetter() == "École")
    }

    @Test func capitalizeFirstLetterLeavesTheRestOfTheStringUnchanged() {
        #expect("kITCHEN".capitalizingFirstLetter() == "KITCHEN")
    }

    @Test func capitalizeFirstLetterReturnsAnEmptyStringUnchanged() {
        #expect("".capitalizingFirstLetter() == "")
    }

    @Test func capitalizeFirstLetterUppercasesAFirstLetterOutsideTheBMP() {
        // DESERET SMALL LETTER LONG I -> DESERET CAPITAL LETTER LONG I
        #expect("\u{10428}\u{10428}".capitalizingFirstLetter() == "\u{10400}\u{10428}")
    }

    @Test func capitalizeFirstLetterLeavesAFirstCharacterWithoutCaseUnchanged() {
        #expect("😀 smile".capitalizingFirstLetter() == "😀 smile")
        #expect("1st floor".capitalizingFirstLetter() == "1st floor")
    }
}
