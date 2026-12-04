#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
import HAKit
import HealthKit

public struct HealthKitService {
    /// Called when HealthKit reports new samples. It's handed HealthKit's completion handler, which must be
    /// called once the change has been dealt with: HealthKit keeps the app awake until then, and redelivers
    /// the change if it never comes.
    public typealias ChangeHandler = (_ completion: @escaping () -> Void) -> Void

    public enum HealthKitServiceError: LocalizedError, Equatable {
        case unavailable
        case noEnabledSensors

        public var errorDescription: String? {
            switch self {
            case .unavailable:
                return L10n.SettingsSensors.Health.Error.unavailable
            case .noEnabledSensors:
                return L10n.SettingsSensors.Health.Error.noEnabledSensors
            }
        }
    }

    private static let healthStore = HKHealthStore()

    public var isAvailable: () -> Bool = {
        HKHealthStore.isHealthDataAvailable() && !Current.isAppExtension
    }

    /// Whether the Apple Health permission sheet was already presented to the user.
    ///
    /// HealthKit never discloses whether read access was granted, so the outcome can't be read back.
    /// What can be observed is that answering the sheet moves the requested types out of
    /// `.notDetermined`, which is enough to tell "never asked" apart from "already asked".
    public var hasRequestedReadAuthorization: () -> Bool = {
        guard HKHealthStore.isHealthDataAvailable(), !Current.isAppExtension else {
            return false
        }

        // Deliberately the whole catalog rather than the enabled metrics: this answers "was the user
        // ever asked", which stays true after they turn every Apple Health sensor back off.
        return HealthKitService.readTypes(for: HealthKitMetric.all).contains {
            healthStore.authorizationStatus(for: $0) != .notDetermined
        }
    }

    /// Asks for read access to the enabled Apple Health sensors only, so the permission sheet stays as
    /// short as the user's selection instead of listing all of HealthKit.
    public var requestReadAuthorization: () async throws -> Void = {
        guard HKHealthStore.isHealthDataAvailable(), !Current.isAppExtension else {
            throw HealthKitServiceError.unavailable
        }

        let types = HealthKitService.enabledReadTypes()

        guard !types.isEmpty else {
            throw HealthKitServiceError.noEnabledSensors
        }

        try await healthStore.requestAuthorization(toShare: Set<HKSampleType>(), read: types)
    }

    /// Reads a single metric over the given window, returning `nil` when the running OS doesn't know the
    /// metric, when it isn't authorized, or when there simply are no samples. An activity summary metric
    /// reads the latest summary of the local calendar days from `start` to `end`: the window is a single
    /// day for a ring's progress, and a few days for a goal, so a goal doesn't drop out every night
    /// before the first sample creates the new day's summary.
    public var queryValue: (HealthKitMetric, Date, Date) async throws -> Double? = { metric, start, end in
        // The same check as `isAvailable`, read through it so the tests can stand in for a device that
        // has Apple Health.
        guard Current.healthKitService.isAvailable() else {
            return nil
        }

        switch metric.aggregation {
        case let .activitySummary(field):
            guard let unit = metric.queryUnit.hkUnit else {
                return nil
            }
            let calendar = Current.calendar()
            let summaries = try await Current.healthKitService.activitySummaries(
                HealthKitService.activitySummaryDay(containing: start, calendar: calendar),
                HealthKitService.activitySummaryDay(containing: end, calendar: calendar)
            )
            return HealthKitService.latestActivitySummary(in: summaries, calendar: calendar)
                .flatMap { field.value(in: $0, unit: unit) }
        case let .sleep(stages):
            guard let categoryType = HealthKitService.sampleType(for: metric) as? HKCategoryType else {
                return nil
            }
            let predicate = HKQuery.predicateForSamples(withStart: start, end: end)
            return try await HealthKitService.sleepMinutes(in: stages, of: categoryType, predicate: predicate)
        case .categoryDuration:
            guard let categoryType = HealthKitService.sampleType(for: metric) as? HKCategoryType else {
                return nil
            }
            let predicate = HKQuery.predicateForSamples(withStart: start, end: end)
            return try await HealthKitService.minutes(of: categoryType, predicate: predicate, start: start, end: end)
        case .stateOfMindValence:
            guard #available(iOS 18.0, *) else {
                return nil
            }
            let predicate = HKQuery.predicateForSamples(withStart: start, end: end)
            return try await HealthKitService.mostRecentValence(predicate: predicate)
        case .cumulativeSum, .mostRecent:
            guard let quantityType = HealthKitService.sampleType(for: metric) as? HKQuantityType,
                  let unit = metric.queryUnit.hkUnit,
                  quantityType.is(compatibleWith: unit) else {
                return nil
            }
            let predicate = HKQuery.predicateForSamples(withStart: start, end: end)

            // A cumulative sum is only legal for cumulative types; anything else falls back to the newest
            // sample, so a mismatch in the catalog can't make HealthKit raise.
            if metric.aggregation == .cumulativeSum, quantityType.aggregationStyle == .cumulative {
                return try await HealthKitService.sum(of: quantityType, unit: unit, predicate: predicate)
            } else {
                return try await HealthKitService.mostRecent(of: quantityType, unit: unit, predicate: predicate)
            }
        }
    }

    /// Observes `metrics` in the background, calling `onChange` whenever HealthKit reports new samples for
    /// one of them. An empty list tears every observation down.
    public var setObservedMetrics: ([HealthKitMetric], @escaping ChangeHandler) -> Void = { metrics, onChange in
        guard HKHealthStore.isHealthDataAvailable(), !Current.isAppExtension else {
            return
        }

        HealthKitService.observations.update(
            to: HealthKitService.observableTypes(for: metrics),
            onChange: onChange
        )
    }

    /// The activity summaries of the local calendar days from `start` to `end`, inclusive, in whatever
    /// order HealthKit returns them. Internal so the tests can answer it without a HealthKit store.
    var activitySummaries: (_ start: DateComponents, _ end: DateComponents) async throws -> [HKActivitySummary] = {
        start, end in
        try await withCheckedThrowingContinuation { continuation in
            let query = HKActivitySummaryQuery(
                predicate: HKQuery.predicate(forActivitySummariesBetweenStart: start, end: end)
            ) { _, summaries, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: summaries ?? [])
                }
            }
            healthStore.execute(query)
        }
    }

    /// The samples of one type within `predicate`, newest first when sorted so. Internal so the tests
    /// can answer it without a HealthKit store.
    var samples: (HKSampleType, NSPredicate, Int, [NSSortDescriptor]?) async throws -> [HKSample] = {
        sampleType, predicate, limit, sortDescriptors in
        try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: sampleType,
                predicate: predicate,
                limit: limit,
                sortDescriptors: sortDescriptors
            ) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: samples ?? [])
                }
            }
            HealthKitService.healthStore.execute(query)
        }
    }

    public init() {}

    private static let observations = Observations()

    private static func sampleType(for metric: HealthKitMetric) -> HKSampleType? {
        sampleType(forIdentifier: metric.identifier)
    }

    private static func sampleType(forIdentifier identifier: String) -> HKSampleType? {
        if identifier.hasPrefix("HKCategoryTypeIdentifier") {
            return HKObjectType.categoryType(forIdentifier: HKCategoryTypeIdentifier(rawValue: identifier))
        }
        if identifier.hasPrefix("HKQuantityTypeIdentifier") {
            return HKObjectType.quantityType(forIdentifier: HKQuantityTypeIdentifier(rawValue: identifier))
        }
        if identifier == HealthKitMetric.stateOfMindIdentifier {
            if #available(iOS 18.0, *) {
                return HKSampleType.stateOfMindType()
            }
            return nil
        }
        // The activity summary type, which is read but isn't a sample type: nothing observes or delivers
        // it. Anything else is a catalog typo, which the tests catch.
        return nil
    }

    /// May repeat a type: every sleep metric reads the same one, and a ring's progress is observed
    /// through the sample type that moves it. Callers dedupe. Internal for the tests.
    static func observableTypes(for metrics: [HealthKitMetric]) -> [HKSampleType] {
        metrics.flatMap { metric -> [HKSampleType] in
            if let field = metric.aggregation.activitySummaryField {
                return field.observedSampleTypes
            }
            guard metric.queryUnit.hkUnit != nil, let type = sampleType(for: metric) else {
                return []
            }
            return [type]
        }
    }

    /// The read types behind the metrics the user turned on. Internal for the tests. Enablement is an allowlist, so a
    /// metric
    /// nobody switched on is simply absent and never gets asked for.
    static func enabledReadTypes() -> Set<HKObjectType> {
        readTypes(for: HealthKitMetric.offered.filter { Current.sensors.isEnabledForAnyServer(uniqueID: $0.uniqueID) })
    }

    /// Internal for the tests: an unauthorized activity summary query answers with no summaries rather
    /// than an error, so forgetting to ask for the summary type would fail silently.
    static func readTypes(for metrics: [HealthKitMetric]) -> Set<HKObjectType> {
        let types: [HKObjectType] = observableTypes(for: metrics)
        var objectTypes = Set(types)
        if metrics.contains(where: { $0.aggregation.activitySummaryField != nil }) {
            objectTypes.insert(HKObjectType.activitySummaryType())
        }
        return objectTypes
    }

    /// The components HealthKit's activity summary predicates match a day by: the local calendar day
    /// containing `date`, era through day, with the calendar attached as HealthKit requires.
    static func activitySummaryDay(containing date: Date, calendar: Calendar) -> DateComponents {
        var day = calendar.dateComponents([.era, .year, .month, .day], from: date)
        day.calendar = calendar
        return day
    }

    /// The summary of the most recent day, or `nil` when there is none. The order HealthKit returns
    /// summaries in isn't documented. Internal for the tests.
    static func latestActivitySummary(in summaries: [HKActivitySummary], calendar: Calendar) -> HKActivitySummary? {
        summaries.max { lhs, rhs in
            let lhsDate = calendar.date(from: lhs.dateComponents(for: calendar)) ?? .distantPast
            let rhsDate = calendar.date(from: rhs.dateComponents(for: calendar)) ?? .distantPast
            return lhsDate < rhsDate
        }
    }

    private static func sum(
        of quantityType: HKQuantityType,
        unit: HKUnit,
        predicate: NSPredicate
    ) async throws -> Double? {
        try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: quantityType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, statistics, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: statistics?.sumQuantity()?.doubleValue(for: unit))
                }
            }
            healthStore.execute(query)
        }
    }

    private static func mostRecent(
        of quantityType: HKQuantityType,
        unit: HKUnit,
        predicate: NSPredicate
    ) async throws -> Double? {
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: quantityType,
                predicate: predicate,
                limit: 1,
                sortDescriptors: [sort]
            ) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    let sample = samples?.first as? HKQuantitySample
                    continuation.resume(returning: sample?.quantity.doubleValue(for: unit))
                }
            }
            healthStore.execute(query)
        }
    }

    /// Minutes the samples within `predicate`'s window last, counting only the part of each that falls
    /// between `start` and `end`, so a session begun before midnight doesn't count yesterday's part.
    private static func minutes(
        of categoryType: HKCategoryType,
        predicate: NSPredicate,
        start: Date,
        end: Date
    ) async throws -> Double? {
        let samples = try await Current.healthKitService.samples(categoryType, predicate, HKObjectQueryNoLimit, nil)
        return minutes(of: samples.map { ($0.startDate, $0.endDate) }, start: start, end: end)
    }

    /// Minutes the spans cover between `start` and `end`, or `nil` when there are none. Time two
    /// spans share counts once: sessions overlap when more than one app records the same one.
    /// Internal for the tests.
    static func minutes(of spans: [(start: Date, end: Date)], start: Date, end: Date) -> Double? {
        guard !spans.isEmpty else { return nil }
        var total: TimeInterval = 0
        var open: (start: Date, end: Date)?

        let clipped = spans
            .map { (start: max($0.start, start), end: min($0.end, end)) }
            .filter { $0.end > $0.start }
            .sorted { $0.start < $1.start }

        for span in clipped {
            guard let current = open, current.end >= span.start else {
                total += open.map { $0.end.timeIntervalSince($0.start) } ?? 0
                open = span
                continue
            }
            open = (current.start, max(current.end, span.end))
        }

        total += open.map { $0.end.timeIntervalSince($0.start) } ?? 0
        return total / 60
    }

    @available(iOS 18.0, *)
    private static func mostRecentValence(predicate: NSPredicate) async throws -> Double? {
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let samples = try await Current.healthKitService.samples(
            HKSampleType.stateOfMindType(),
            predicate,
            1,
            [sort]
        )
        return (samples.first as? HKStateOfMind)?.valence
    }

    /// Minutes spent in `stages` during the most recent night within `predicate`'s window.
    private static func sleepMinutes(
        in stages: Set<HealthKitSleepStage>,
        of categoryType: HKCategoryType,
        predicate: NSPredicate
    ) async throws -> Double? {
        let samples: [HKCategorySample] = try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: categoryType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: nil
            ) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: samples?.compactMap { $0 as? HKCategorySample } ?? [])
                }
            }
            healthStore.execute(query)
        }

        let sleepSamples = samples.compactMap { sample in
            HealthKitSleepStage(sleepAnalysisValue: sample.value).map {
                HealthKitSleepSample(start: sample.startDate, end: sample.endDate, stage: $0)
            }
        }

        return HealthKitSleepSummary
            .latestNight(in: sleepSamples, calendar: Current.calendar())?
            .minutes(in: stages)
    }

    /// Owns the running observer queries, keyed by sample type identifier.
    private final class Observations {
        private let activeQueries = HAProtected<[String: HKObserverQuery]>(value: [:])
        /// Kept apart from the queries so a query, which outlives the `update` that started it, always
        /// reports to the newest handler.
        private let changeHandler = HAProtected<ChangeHandler?>(value: nil)

        func update(to types: [HKSampleType], onChange: @escaping ChangeHandler) {
            let wanted = Set(types.map(\.identifier))
            changeHandler.mutate { $0 = onChange }

            activeQueries.mutate { queries in
                for (identifier, query) in queries.filter({ !wanted.contains($0.key) }) {
                    queries[identifier] = nil
                    stop(observing: identifier, query: query)
                }

                for type in types where queries[type.identifier] == nil {
                    queries[type.identifier] = start(observing: type)
                }
            }
        }

        private func start(observing type: HKSampleType) -> HKObserverQuery {
            let query = HKObserverQuery(sampleType: type, predicate: nil) { [self] _, completionHandler, error in
                guard let error else {
                    reportChange(completionHandler)
                    return
                }
                // Left unanswered, HealthKit redelivers and eventually gives up on background delivery.
                Current.Log.error("health observer query for \(type.identifier) failed: \(error)")
                completionHandler()
            }

            HealthKitService.healthStore.execute(query)

            HealthKitService.healthStore.enableBackgroundDelivery(for: type, frequency: .immediate) { _, error in
                if let error {
                    Current.Log.error("failed enabling health background delivery for \(type.identifier): \(error)")
                }
            }

            return query
        }

        private func reportChange(_ completion: @escaping () -> Void) {
            guard let onChange = changeHandler.read({ $0 }) else {
                completion()
                return
            }
            onChange(completion)
        }

        private func stop(observing identifier: String, query: HKObserverQuery) {
            HealthKitService.healthStore.stop(query)

            guard let type = HealthKitService.sampleType(forIdentifier: identifier) else {
                return
            }

            HealthKitService.healthStore.disableBackgroundDelivery(for: type) { _, error in
                if let error {
                    Current.Log.error("failed disabling health background delivery for \(identifier): \(error)")
                }
            }
        }
    }
}
#endif
