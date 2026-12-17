import Foundation

/// How large a difference may get in one unit before it is counted in the next, the frontend's
/// `Thresholds` (`src/common/util/select-unit.ts`).
public struct RelativeTimeThresholds: Hashable, Sendable {
    /// Seconds to minute.
    public var second: Double
    /// Minutes to hour.
    public var minute: Double
    /// Hour to day.
    public var hour: Double
    /// Day to week.
    public var day: Int
    /// Week to months.
    public var week: Int
    /// Month to years.
    public var month: Int

    /// The defaults are the frontend's `DEFAULT_THRESHOLDS`.
    public init(
        second: Double = 59,
        minute: Double = 59,
        hour: Double = 22,
        day: Int = 5,
        week: Int = 4,
        month: Int = 11
    ) {
        self.second = second
        self.minute = minute
        self.hour = hour
        self.day = day
        self.week = week
        self.month = month
    }
}
