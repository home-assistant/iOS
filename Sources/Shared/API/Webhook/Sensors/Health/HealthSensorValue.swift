#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation

public struct HealthSensorValue: Equatable, Sendable {
    public let metric: HealthKitMetric
    /// `nil` when HealthKit has no sample for the metric, or when the read failed — `isUnreadable` tells
    /// the two apart.
    public let value: Double?
    /// `true` when HealthKit refused the read — a locked device, or access revoked.
    public let isUnreadable: Bool
    /// Completed-day totals keyed by local ISO calendar date; absent days are not zeros.
    public let dailyTotals: [String: Int]?
    /// The date represented by the state of a completed-day metric, even when that day has no data.
    public let completedDate: String?

    public init(
        metric: HealthKitMetric,
        value: Double?,
        isUnreadable: Bool = false,
        dailyTotals: [String: Int]? = nil,
        completedDate: String? = nil
    ) {
        self.metric = metric
        self.value = value
        self.isUnreadable = isUnreadable
        self.dailyTotals = dailyTotals
        self.completedDate = completedDate
    }
}
#endif
