import Foundation

/// When to ask again for the watch to be signed in, to someone who put it off.
public struct SignInReminder {
    public enum Interval {
        /// Once on each day the app is opened: what the watch does.
        case day
        /// Once a week: what the iPhone does.
        case week
    }

    private static let key = "watchSignInReminderShownAt"

    private let interval: Interval
    private let defaults: UserDefaults
    private let calendar: Calendar

    public init(interval: Interval, defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        self.interval = interval
        self.defaults = defaults
        self.calendar = calendar
    }

    public func isDue(at date: Date = Current.date()) -> Bool {
        // A time still to come was written with the clock set wrong.
        guard let last = defaults.object(forKey: Self.key) as? Date, last <= date else {
            return true
        }
        switch interval {
        case .day: return !calendar.isDate(last, inSameDayAs: date)
        case .week: return calendar.date(byAdding: .day, value: 7, to: last).map { $0 <= date } ?? true
        }
    }

    public func markShown(at date: Date = Current.date()) {
        defaults.set(date, forKey: Self.key)
    }

    /// Asks at the next opportunity, whenever the last time was.
    public func reset() {
        defaults.removeObject(forKey: Self.key)
    }
}
