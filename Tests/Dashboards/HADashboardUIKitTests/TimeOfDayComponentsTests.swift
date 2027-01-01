@testable import HADashboardUIKit
import Testing

/// A time as a time input holds it, on a 24-hour clock and on one with AM and PM.
struct TimeOfDayComponentsTests {
    @Test func aTwentyFourHourClockHoldsTheTimeAsItIs() {
        let components = TimeOfDay(hour: 17, minute: 5, second: 9).components(twelveHour: false)

        #expect((components.hours, components.minutes, components.seconds) == (17, 5, 9))
    }

    @Test(arguments: [
        (0, 12, HADayPeriod.am),
        (1, 1, .am),
        (11, 11, .am),
        (12, 12, .pm),
        (13, 1, .pm),
        (23, 11, .pm),
    ])
    func aTwelveHourClockHasMidnightAndNoonAtTwelve(hour: Int, shown: Int, period: HADayPeriod) {
        let components = TimeOfDay(hour: hour, minute: 30).components(twelveHour: true)

        #expect(components.hours == shown)
        #expect(components.period == period)
        #expect(TimeOfDay(components, twelveHour: true) == TimeOfDay(hour: hour, minute: 30))
    }

    @Test func whatIsTypedIsKeptOnTheClock() {
        #expect(TimeOfDay(HATimeComponents(hours: 30, minutes: 75), twelveHour: false) == TimeOfDay(
            hour: 23,
            minute: 59
        ))
        #expect(TimeOfDay(HATimeComponents(hours: -1, minutes: -5), twelveHour: false) == TimeOfDay(hour: 0, minute: 0))
    }
}
