import Foundation

/// A duration as separate fields, the frontend's `HaDurationData`
/// (`src/components/ha-duration-input.ts`).
///
/// The fields are written as they are: 90 minutes stay 90 minutes, nothing is carried over into
/// hours.
public struct DurationData: Hashable, Sendable {
    public var days: Double?
    public var hours: Double?
    public var minutes: Double?
    public var seconds: Double?
    public var milliseconds: Double?

    public init(
        days: Double? = nil,
        hours: Double? = nil,
        minutes: Double? = nil,
        seconds: Double? = nil,
        milliseconds: Double? = nil
    ) {
        self.days = days
        self.hours = hours
        self.minutes = minutes
        self.seconds = seconds
        self.milliseconds = milliseconds
    }
}
