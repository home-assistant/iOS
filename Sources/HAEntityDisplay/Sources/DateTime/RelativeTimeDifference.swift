import Foundation

/// The distance between two moments in the unit that reads best, what the frontend's `selectUnit`
/// returns. A negative value is in the past.
public struct RelativeTimeDifference: Hashable, Sendable {
    public var value: Int
    public var unit: RelativeTimeUnit

    public init(value: Int, unit: RelativeTimeUnit) {
        self.value = value
        self.unit = unit
    }
}
