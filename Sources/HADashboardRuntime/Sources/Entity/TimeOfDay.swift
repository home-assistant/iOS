import Foundation

/// A time of day as the server writes one: `13:05:00`.
public struct TimeOfDay: Equatable {
    public var hour: Int
    public var minute: Int
    public var second: Int

    public init(hour: Int, minute: Int, second: Int = 0) {
        self.hour = hour
        self.minute = minute
        self.second = second
    }

    /// - Parameter text: hours and minutes on a 24 hour clock, with or without seconds.
    public init?(_ text: String) {
        let parts = text.split(separator: ":").map { Int($0) }
        guard parts.count == 2 || parts.count == 3, let hour = parts[0], let minute = parts[1],
              (0 ..< 24).contains(hour), (0 ..< 60).contains(minute) else {
            return nil
        }
        self.init(hour: hour, minute: minute, second: parts.count == 3 ? parts[2] ?? 0 : 0)
    }

    /// `13:05:00`.
    public var text: String {
        String(format: "%02d:%02d:%02d", hour, minute, second)
    }
}
