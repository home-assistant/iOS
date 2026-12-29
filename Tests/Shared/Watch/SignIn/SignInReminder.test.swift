import Foundation
@testable import Shared
import Testing

struct SignInReminderTests {
    private let defaults: UserDefaults
    private let calendar: Calendar
    private let evening: Date

    init() throws {
        self.defaults = try #require(UserDefaults(suiteName: "SignInReminderTests-\(UUID().uuidString)"))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        self.calendar = calendar
        self.evening = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 27, hour: 22)))
    }

    private func reminder(_ interval: SignInReminder.Interval) -> SignInReminder {
        SignInReminder(interval: interval, defaults: defaults, calendar: calendar)
    }

    @Test(arguments: [SignInReminder.Interval.day, .week])
    func isDueUntilItWasShown(interval: SignInReminder.Interval) {
        let reminder = reminder(interval)
        #expect(reminder.isDue(at: evening))
        reminder.markShown(at: evening)
        #expect(!reminder.isDue(at: evening.addingTimeInterval(60)))
        reminder.reset()
        #expect(reminder.isDue(at: evening.addingTimeInterval(60)))
    }

    /// Three hours later is another day.
    @Test func theWatchAsksOnceOnEachDay() {
        let reminder = reminder(.day)
        reminder.markShown(at: evening)
        #expect(!reminder.isDue(at: evening.addingTimeInterval(3600)))
        #expect(reminder.isDue(at: evening.addingTimeInterval(3 * 3600)))
    }

    @Test func theIPhoneAsksOnceAWeek() {
        let reminder = reminder(.week)
        reminder.markShown(at: evening)
        #expect(!reminder.isDue(at: evening.addingTimeInterval(6 * 86400)))
        #expect(reminder.isDue(at: evening.addingTimeInterval(7 * 86400)))
    }

    @Test func aClockThatWasAheadDoesNotSilenceIt() {
        let reminder = reminder(.week)
        reminder.markShown(at: evening.addingTimeInterval(365 * 86400))
        #expect(reminder.isDue(at: evening))
    }
}
