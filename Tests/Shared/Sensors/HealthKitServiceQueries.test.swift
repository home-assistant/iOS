import Foundation
import HealthKit
@testable import Shared
import SharedTesting
import Testing

/// `HealthKitService`'s default closures as the app runs them (not an extension), up to the point
/// where they would reach `HKHealthStore`: this test bundle has no HealthKit entitlement, and a store
/// query without one never answers. The store itself is exercised from the hosted app tests.
@Suite(.isolatedEnvironment { $0.isAppExtension = false })
struct HealthKitServiceQueriesTests {
    private let service = HealthKitService()
    private let start = Date(timeIntervalSince1970: 1_780_000_000)
    private var end: Date { start.addingTimeInterval(86400) }

    private func metric(
        identifier: String,
        queryUnit: HealthKitMetricUnit,
        aggregation: HealthKitMetricAggregation
    ) -> HealthKitMetric {
        HealthKitMetric(
            uniqueID: "test_\(identifier)",
            identifier: identifier,
            name: "Test",
            icon: "mdi:test",
            unit: nil,
            queryUnit: queryUnit,
            aggregation: aggregation,
            category: .activity
        )
    }

    @Test func requestingAuthorizationWithNothingEnabledFails() async throws {
        let suiteName = "HealthKitServiceQueriesTests.\(UUID().uuidString)"
        let prefs = try #require(UserDefaults(suiteName: suiteName))
        defer { prefs.removePersistentDomain(forName: suiteName) }
        Current.settingsStore = SettingsStore(prefs: prefs)
        Current.sensors = SensorContainer()
        await #expect(throws: HealthKitService.HealthKitServiceError.noEnabledSensors) {
            try await service.requestReadAuthorization()
        }
    }

    @Test func unmappableMetricsReadNil() async throws {
        // A quantity metric whose unit HealthKit can't convert to.
        let incompatible = metric(
            identifier: HKQuantityTypeIdentifier.stepCount.rawValue,
            queryUnit: .kilogram,
            aggregation: .cumulativeSum
        )
        try await #expect(service.queryValue(incompatible, start, end) == nil)
        try await #expect(service.queryDailySums(incompatible, start, end, Current.calendar()).isEmpty)

        // An identifier that is neither a quantity nor a category type.
        let unknown = metric(identifier: "NotAHealthKitType", queryUnit: .count, aggregation: .mostRecent)
        try await #expect(service.queryValue(unknown, start, end) == nil)

        // A sleep metric that points at a quantity type.
        let sleepOnQuantity = metric(
            identifier: HKQuantityTypeIdentifier.stepCount.rawValue,
            queryUnit: .minute,
            aggregation: .sleep(stages: [.core])
        )
        try await #expect(service.queryValue(sleepOnQuantity, start, end) == nil)
    }
}
