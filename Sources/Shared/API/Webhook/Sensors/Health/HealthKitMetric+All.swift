#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation

// TODO: Grow the catalog in follow-up PRs. Deliberately left out of the first release, roughly in
// the order they've been asked for:
//   - Mobility: walking speed, step length, asymmetry, double support, stair speeds, six-minute
//     walk distance.
//   - Hearing: environmental sound reduction.
//   - The rest of Nutrition: the macro and micronutrient breakdown, caffeine, dietary energy.
//   - Sport-specific activity: cycling power and cadence, running form, swimming, rowing, skiing,
//     paddle sports, workout effort scores.
//   - Other: underwater depth, water temperature, UV exposure, insulin delivery, blood alcohol.
// Adding one back is a catalog entry plus, if its category is gone, a `HealthKitMetricCategory`
// case and its localized name.

public extension HealthKitMetric {
    /// Every Apple Health metric the app knows how to report, grouped by category.
    ///
    /// This is deliberately a subset of HealthKit: the metrics the Android companion already reports
    /// through Health Connect, plus the ones named in the iOS feature requests. Metrics whose
    /// `identifier` or unit the running version of iOS doesn't provide are skipped when a query runs,
    /// so the list can still name types newer than the deployment target.
    static let all: [HealthKitMetric] = [
        activityMetrics,
        bodyMetrics,
        heartMetrics,
        nutritionMetrics,
        respiratoryMetrics,
        sleepMetrics,
        vitalsMetrics,
        labsMetrics,
    ].flatMap { $0 }

    /// The metrics of one category, in the order they should be displayed.
    static func metrics(in category: HealthKitMetricCategory) -> [HealthKitMetric] {
        all.filter { $0.category == category }
    }

    /// The metrics this build lists, which leaves out the Labs ones where they aren't offered.
    static var offered: [HealthKitMetric] {
        all.filter { SensorLabs.isOffered(uniqueID: $0.uniqueID) }
    }

    /// The metrics of one category this build lists, in the order they should be displayed.
    static func offeredMetrics(in category: HealthKitMetricCategory) -> [HealthKitMetric] {
        metrics(in: category).filter { SensorLabs.isOffered(uniqueID: $0.uniqueID) }
    }

    static func metric(uniqueID: String) -> HealthKitMetric? {
        allByUniqueID[uniqueID]
    }

    private static let allByUniqueID: [String: HealthKitMetric] = Dictionary(
        all.map { ($0.uniqueID, $0) },
        uniquingKeysWith: { first, _ in first }
    )
}
#endif
