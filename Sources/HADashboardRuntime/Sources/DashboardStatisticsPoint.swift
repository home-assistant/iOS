import Foundation

/// The statistics of an entity over one stretch of time, as the recorder keeps them: what its
/// readings averaged, and the lowest and highest of them.
public struct DashboardStatisticsPoint: Equatable, Sendable {
    public let start: Date
    public let end: Date
    public let mean: Double?
    public let min: Double?
    public let max: Double?
    /// The reading at the end of the stretch, for what is counted rather than measured.
    public let state: Double?

    public init(
        start: Date,
        end: Date,
        mean: Double? = nil,
        min: Double? = nil,
        max: Double? = nil,
        state: Double? = nil
    ) {
        self.start = start
        self.end = end
        self.mean = mean
        self.min = min
        self.max = max
        self.state = state
    }

    /// One stretch as `recorder/statistics_during_period` sends it, its times in milliseconds.
    public init?(_ value: HADashboardValue) {
        guard let start = value["start"]?.doubleValue, let end = value["end"]?.doubleValue else {
            return nil
        }
        self.init(
            start: Date(timeIntervalSince1970: start / 1000),
            end: Date(timeIntervalSince1970: end / 1000),
            mean: value["mean"]?.doubleValue,
            min: value["min"]?.doubleValue,
            max: value["max"]?.doubleValue,
            state: value["state"]?.doubleValue
        )
    }

    /// What a line through the stretches goes through: the average, or the reading where there is
    /// none.
    public var value: Double? {
        mean ?? state
    }

    /// Whether an entity is one the frontend draws from statistics in its details: a sensor that
    /// says how its readings add up, on a server that records.
    public static func areKept(for entityId: String, attributes: [String: Any], components: Set<String>) -> Bool {
        Domain(entityId: entityId) == .sensor && attributes["state_class"] != nil && components.contains("recorder")
    }
}
