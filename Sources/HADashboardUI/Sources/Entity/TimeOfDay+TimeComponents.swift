import Foundation

extension TimeOfDay {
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
}
