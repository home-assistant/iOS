#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
import HealthKit

/// The parts of `HKHealthStore` that `HealthKitService` uses.
protocol HealthKitStore: AnyObject {
    func authorizationStatus(for type: HKObjectType) -> HKAuthorizationStatus
    func requestAuthorization(toShare typesToShare: Set<HKSampleType>, read typesToRead: Set<HKObjectType>) async throws
    func execute(_ query: HKQuery)
    func stop(_ query: HKQuery)
    func dailyStatistics(
        in collection: HKStatisticsCollection?,
        from start: Date,
        to end: Date
    ) -> [(startDate: Date, quantity: HKQuantity?)]
    func enableBackgroundDelivery(
        for type: HKObjectType,
        frequency: HKUpdateFrequency,
        withCompletion completion: @escaping @Sendable (Bool, (any Error)?) -> Void
    )
    func disableBackgroundDelivery(
        for type: HKObjectType,
        withCompletion completion: @escaping @Sendable (Bool, (any Error)?) -> Void
    )
}

extension HKHealthStore: HealthKitStore {
    func dailyStatistics(
        in collection: HKStatisticsCollection?,
        from start: Date,
        to end: Date
    ) -> [(startDate: Date, quantity: HKQuantity?)] {
        var buckets = [(startDate: Date, quantity: HKQuantity?)]()
        collection?.enumerateStatistics(from: start, to: end) { statistics, _ in
            buckets.append((statistics.startDate, statistics.sumQuantity()))
        }
        return buckets
    }
}
#endif
