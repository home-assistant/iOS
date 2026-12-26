import Foundation
import HealthKit
@testable import Shared
import SharedTesting
import Testing

/// `HealthKitService` against a stand-in for `HKHealthStore`: what it asks HealthKit for, and the
/// observer queries and background delivery it starts and stops. The store and the running
/// observations are process-wide, so the suite runs as shared state.
@Suite(.sharedState)
struct HealthKitServiceStoreSeamTests {
    private struct DeliveryRefused: Error {}

    private final class FakeStore: HealthKitStore, @unchecked Sendable {
        var status: (HKObjectType) -> HKAuthorizationStatus = { _ in .notDetermined }
        private(set) var requestedReadTypes: Set<HKObjectType>?
        private(set) var executed: [String] = []
        private(set) var stopped = 0
        private(set) var enabled: [String] = []
        private(set) var disabled: [String] = []
        var onStatisticsCollectionQuery: ((HKStatisticsCollectionQuery) -> Void)?

        func authorizationStatus(for type: HKObjectType) -> HKAuthorizationStatus { status(type) }

        func requestAuthorization(
            toShare typesToShare: Set<HKSampleType>,
            read typesToRead: Set<HKObjectType>
        ) async throws {
            requestedReadTypes = typesToRead
        }

        func execute(_ query: HKQuery) {
            executed.append((query as? HKObserverQuery)?.objectType?.identifier ?? "?")
            if let collectionQuery = query as? HKStatisticsCollectionQuery {
                onStatisticsCollectionQuery?(collectionQuery)
            }
        }

        func stop(_ query: HKQuery) { stopped += 1 }

        func enableBackgroundDelivery(
            for type: HKObjectType,
            frequency: HKUpdateFrequency,
            withCompletion completion: @escaping @Sendable (Bool, (any Error)?) -> Void
        ) {
            enabled.append(type.identifier)
            completion(false, DeliveryRefused())
        }

        func disableBackgroundDelivery(
            for type: HKObjectType,
            withCompletion completion: @escaping @Sendable (Bool, (any Error)?) -> Void
        ) {
            disabled.append(type.identifier)
            completion(false, DeliveryRefused())
        }
    }

    private let service = HealthKitService()

    private func withStore(_ body: (FakeStore) async throws -> Void) async rethrows {
        let store = FakeStore()
        let previous = HealthKitService.healthStore
        HealthKitService.healthStore = store
        defer { HealthKitService.healthStore = previous }
        Current.isAppExtension = false
        try await body(store)
    }

    @Test func accessCountsAsRequestedOnceAnyTypeWasAnswered() async {
        await withStore { store in
            #expect(service.hasRequestedReadAuthorization() == false)

            store.status = { $0 == HKObjectType.activitySummaryType() ? .sharingDenied : .notDetermined }
            #expect(service.hasRequestedReadAuthorization())
        }
    }

    @Test func accessIsRequestedForTheEnabledMetricsOnly() async throws {
        try await withStore { store in
            let suiteName = "HealthKitServiceStoreSeamTests.\(UUID().uuidString)"
            let prefs = try #require(UserDefaults(suiteName: suiteName))
            defer { prefs.removePersistentDomain(forName: suiteName) }
            Current.settingsStore = SettingsStore(prefs: prefs)
            let servers = FakeServerManager(initial: 1)
            Current.servers = servers
            Current.sensors = SensorContainer()
            let server = try #require(servers.all.first)
            Current.sensors.setEnabled(true, forUniqueID: HealthKitMetric.steps.uniqueID, on: server)

            try await service.requestReadAuthorization()

            let stepCount = try #require(HKObjectType.quantityType(forIdentifier: .stepCount))
            #expect(store.requestedReadTypes == [stepCount])
        }
    }

    @Test func historyQueriesOneCollectionAndHandlesAnEmptyAnswer() async throws {
        try await withStore { store in
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = try #require(TimeZone(identifier: "Asia/Kolkata"))
            let start = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 19)))
            let end = try #require(calendar.date(byAdding: .day, value: 7, to: start))
            store.onStatisticsCollectionQuery = { query in
                #expect(query.anchorDate == start)
                #expect(query.intervalComponents.day == 1)
                #expect(query.options == .cumulativeSum)
                query.initialResultsHandler?(query, nil, nil)
            }

            let totals = try await service.queryDailySums(.stepsHistory, start, end, calendar)
            #expect(totals.isEmpty)
            #expect(store.executed.count == 1)
        }
    }

    @Test func historyQueryPropagatesStoreErrors() async throws {
        try await withStore { store in
            let calendar = Calendar(identifier: .gregorian)
            let end = calendar.startOfDay(for: Date())
            let start = try #require(calendar.date(byAdding: .day, value: -7, to: end))
            store.onStatisticsCollectionQuery = { query in
                query.initialResultsHandler?(query, nil, DeliveryRefused())
            }

            await #expect(throws: DeliveryRefused.self) {
                try await service.queryDailySums(.stepsHistory, start, end, calendar)
            }
            #expect(store.executed.count == 1)
        }
    }

    @Test func observingStartsAndStopsOneQueryPerType() async throws {
        try await withStore { store in
            let ring = try #require(HealthKitMetric.all.first {
                $0.aggregation.activitySummaryField?.observedSampleTypes.isEmpty == false
            })
            let ringTypes = HealthKitService.observableTypes(for: [ring]).map(\.identifier)
            let steps = HKQuantityTypeIdentifier.stepCount.rawValue

            service.setObservedMetrics([.steps, ring]) { completion in completion() }
            #expect(Set(store.executed) == Set([steps] + ringTypes))
            #expect(Set(store.enabled) == Set([steps] + ringTypes))

            service.setObservedMetrics([.steps]) { completion in completion() }
            #expect(Set(store.disabled) == Set(ringTypes))
            #expect(store.executed.count == 1 + ringTypes.count)

            service.setObservedMetrics([]) { completion in completion() }
            #expect(Set(store.disabled) == Set([steps] + ringTypes))
            #expect(store.stopped == 1 + ringTypes.count)
        }
    }
}
