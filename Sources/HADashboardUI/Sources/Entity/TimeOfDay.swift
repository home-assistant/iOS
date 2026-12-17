import Foundation

/// A time of day as the server writes one: `13:05:00`.
struct TimeOfDay: Equatable {
    var hour: Int
    var minute: Int
    var second: Int

    init(hour: Int, minute: Int, second: Int = 0) {
        self.hour = hour
        self.minute = minute
        self.second = second
    }

    /// - Parameter text: hours and minutes on a 24 hour clock, with or without seconds.
    init?(_ text: String) {
        let parts = text.split(separator: ":").map { Int($0) }
        guard parts.count == 2 || parts.count == 3, let hour = parts[0], let minute = parts[1],
              (0 ..< 24).contains(hour), (0 ..< 60).contains(minute) else {
            return nil
        }
        self.init(hour: hour, minute: minute, second: parts.count == 3 ? parts[2] ?? 0 : 0)
    }

    /// What a time input holds for this time, on a clock with or without an AM and a PM.
    func components(twelveHour: Bool) -> HATimeComponents {
        guard twelveHour else {
            return HATimeComponents(hours: hour, minutes: minute, seconds: second)
        }
        return HATimeComponents(
            hours: hour.isMultiple(of: 12) ? 12 : hour % 12,
            minutes: minute,
            seconds: second,
            period: hour < 12 ? .am : .pm
        )
    }

    /// The time a time input holds, read back from either clock.
    init(_ components: HATimeComponents, twelveHour: Bool) {
        var hour = components.hours
        if twelveHour {
            hour = hour % 12 + (components.period == .pm ? 12 : 0)
        }
        self.init(hour: min(max(hour, 0), 23), minute: min(max(components.minutes, 0), 59), second: components.seconds)
    }

    /// `13:05:00`.
    var text: String {
        String(format: "%02d:%02d:%02d", hour, minute, second)
    }
}
