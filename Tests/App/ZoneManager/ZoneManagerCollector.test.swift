import CoreLocation
import Foundation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import UIKit
import XCTest

class ZoneManagerCollectorTests: XCTestCase {
    private final class FakeBeaconScanBackgroundExecution: BeaconScanBackgroundExecution {
        private var expirationHandler: (() -> Void)?
        var expiresOnBegin = false
        private(set) var beginCount = 0
        private(set) var endCount = 0

        func begin(expirationHandler: @escaping () -> Void) {
            guard self.expirationHandler == nil else { return }
            beginCount += 1
            self.expirationHandler = expirationHandler
            if expiresOnBegin {
                expire()
            }
        }

        func end() {
            guard expirationHandler != nil else { return }
            endCount += 1
            expirationHandler = nil
        }

        func expire() {
            expirationHandler?()
            end()
        }
    }

    private final class TestScheduler {
        private(set) var now = Date(timeIntervalSince1970: 1000)
        private var jobs: [(deadline: Date, work: DispatchWorkItem)] = []

        func schedule(after delay: TimeInterval, work: DispatchWorkItem) {
            jobs.append((now.addingTimeInterval(delay), work))
        }

        func advance(by interval: TimeInterval) {
            let target = now.addingTimeInterval(interval)
            while let index = jobs.indices.filter({ jobs[$0].deadline <= target })
                .min(by: { jobs[$0].deadline < jobs[$1].deadline }) {
                let job = jobs.remove(at: index)
                now = job.deadline
                if !job.work.isCancelled {
                    job.work.perform()
                }
            }
            now = target
        }
    }

    private var settingsStore: PrivateSettingsStore!
    private var previousIsTestFlight = false
    private var scheduler: TestScheduler!
    private var database: DatabaseQueue!
    private var previousDatabase: (() -> DatabaseQueue)!
    private var delegate: FakeZoneManagerCollectorDelegate!
    private var locationManager: FakeCLLocationManager!
    private var collector: ZoneManagerCollectorImpl!
    private var backgroundExecution: FakeBeaconScanBackgroundExecution!
    private var isApplicationActive = true

    enum TestError: Error {
        case anyError
    }

    override func setUpWithError() throws {
        try super.setUpWithError()
        settingsStore = PrivateSettingsStore()
        Current.settingsStore.locationSources.zone = true
        previousIsTestFlight = Current.isTestFlight
        Current.isTestFlight = true

        database = try DatabaseQueue()
        try AppZoneTable().createIfNeeded(database: database)
        previousDatabase = Current.database
        Current.database = { self.database }

        scheduler = TestScheduler()
        locationManager = FakeCLLocationManager()
        delegate = FakeZoneManagerCollectorDelegate()
        backgroundExecution = FakeBeaconScanBackgroundExecution()
        collector = makeCollector(backgroundExecution: backgroundExecution)
        collector.delegate = delegate
    }

    override func tearDown() {
        Current.database = previousDatabase
        Current.isTestFlight = previousIsTestFlight
        collector = nil
        delegate = nil
        locationManager = nil
        backgroundExecution = nil
        scheduler = nil
        database = nil
        settingsStore.restore()
        settingsStore = nil

        super.tearDown()
    }

    private func makeCollector(
        beaconVerificationTimeout: TimeInterval = 25,
        opportunisticBeaconScanDuration: TimeInterval = 25,
        beaconExitReconciliationDuration: TimeInterval = 8,
        beaconExitMinimumEmptySamples: Int = 3,
        beaconRangingRetryLimit: Int = 2,
        beaconRangingRetryDelay: TimeInterval = 1,
        backgroundExecution: BeaconScanBackgroundExecution? = nil
    ) -> ZoneManagerCollectorImpl {
        let scheduler = scheduler!
        return ZoneManagerCollectorImpl(
            beaconVerificationTimeout: beaconVerificationTimeout,
            opportunisticBeaconScanDuration: opportunisticBeaconScanDuration,
            beaconExitReconciliationDuration: beaconExitReconciliationDuration,
            beaconExitMinimumEmptySamples: beaconExitMinimumEmptySamples,
            beaconRangingRetryLimit: beaconRangingRetryLimit,
            beaconRangingRetryDelay: beaconRangingRetryDelay,
            backgroundExecution: backgroundExecution ?? self.backgroundExecution,
            now: { scheduler.now },
            isApplicationActive: { self.isApplicationActive },
            schedule: { scheduler.schedule(after: $0, work: $1) }
        )
    }

    func testProductionKeepsLegacyBeaconEventsWithoutRangingOrBackgroundLease() throws {
        Current.isTestFlight = false
        let region = try storedBeaconRegion(entityId: "production")
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.startBackgroundBeaconMonitoring(in: [region], manager: locationManager)
        collector.startOpportunisticBeaconScanning(in: [region], manager: locationManager)
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .inside), .region(region, .outside)])
        XCTAssertTrue(locationManager.startedRangingConstraints.isEmpty)
        XCTAssertEqual(backgroundExecution.beginCount, 0)
        XCTAssertEqual(locationManager.startUpdatingLocationCount, 0)
    }

    func testDidFailDoesLog() {
        collector.locationManager(locationManager, didFailWithError: TestError.anyError)
        XCTAssertEqual(delegate.states.count, 1)

        guard let state = delegate.states.first else {
            return
        }

        switch state {
        case .didError(TestError.anyError):
            // pass
            break
        default:
            XCTFail("expected error, got \(state)")
        }
    }

    func testDidFailMonitoringDoesLog() {
        let region = CLCircularRegion()
        collector.locationManager(locationManager, monitoringDidFailFor: region, withError: TestError.anyError)
        XCTAssertEqual(delegate.states.count, 1)

        guard let state = delegate.states.first else {
            return
        }

        switch state {
        case .didFailMonitoring(region, TestError.anyError):
            // pass
            break
        default:
            XCTFail("expected error, got \(state)")
        }
    }

    func testRangingFailureRetriesActiveConstraintAtMostTwice() throws {
        let region = CLBeaconRegion(uuid: UUID(), identifier: "beacon_region")
        collector = makeCollector(beaconRangingRetryLimit: 2, beaconRangingRetryDelay: 0)
        collector.delegate = delegate
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)

        let rangingDelegate: CLLocationManagerDelegate = collector
        let onFailure = try XCTUnwrap(rangingDelegate.locationManager(_:didFailRangingFor:error:))
        onFailure(
            locationManager,
            region.beaconIdentityConstraint,
            TestError.anyError
        )
        scheduler.advance(by: 0.01)
        onFailure(
            locationManager,
            region.beaconIdentityConstraint,
            TestError.anyError
        )
        scheduler.advance(by: 0.01)
        onFailure(
            locationManager,
            region.beaconIdentityConstraint,
            TestError.anyError
        )
        scheduler.advance(by: 0.01)

        XCTAssertEqual(locationManager.startedRangingConstraints.count, 3)
    }

    func testRangingRetryBudgetResetsAfterFinalOwnerStops() {
        let region = CLBeaconRegion(uuid: UUID(), identifier: "beacon_region")
        collector = makeCollector(
            beaconVerificationTimeout: 0.01,
            beaconRangingRetryLimit: 1,
            beaconRangingRetryDelay: 0
        )
        collector.delegate = delegate

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.locationManager(
            locationManager,
            didFailRangingFor: region.beaconIdentityConstraint,
            error: TestError.anyError
        )
        scheduler.advance(by: 0.03)

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.locationManager(
            locationManager,
            didFailRangingFor: region.beaconIdentityConstraint,
            error: TestError.anyError
        )
        scheduler.advance(by: 0.01)

        XCTAssertEqual(locationManager.startedRangingConstraints.count, 4)
    }

    func testPendingExpirationPreservesForegroundOwnerForSharedConstraint() throws {
        let region = try storedBeaconRegion(entityId: "beacon_region")
        let sample = RangedBeaconSample(proximity: .near, rssi: -55)

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        backgroundExecution.expire()

        XCTAssertTrue(locationManager.stoppedRangingConstraints.isEmpty)

        collector.didRange(
            samples: [sample],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertEqual(delegate.events, [
            .init(eventType: .region(region, .inside), associatedZone: AppZone.zone(identifier: region.identifier)),
        ])
    }

    func testSharedBeaconConstraintRoutesEntryToEveryRegion() throws {
        let uuid = UUID()
        let first = try storedBeaconRegion(entityId: "first", uuid: uuid)
        let second = try storedBeaconRegion(entityId: "second", uuid: uuid)
        let beacon = RangedBeaconSample(proximity: .near, rssi: -55)

        collector.locationManager(locationManager, didDetermineState: .inside, for: first)
        collector.locationManager(locationManager, didDetermineState: .inside, for: second)
        collector.didRange(
            samples: [beacon],
            satisfying: first.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events.count, 2)
        XCTAssertEqual(Set(delegate.events.map(\.description)), Set([
            ZoneManagerEvent(
                eventType: .region(first, .inside),
                associatedZone: AppZone.zone(identifier: first.identifier),
                beaconDiagnostic: .init(proximity: "near", rssi: -55, isAppActive: true)
            ).description,
            ZoneManagerEvent(
                eventType: .region(second, .inside),
                associatedZone: AppZone.zone(identifier: second.identifier),
                beaconDiagnostic: .init(proximity: "near", rssi: -55, isAppActive: true)
            ).description,
        ]))
    }

    func testBeaconDiagnosticUsesInjectedApplicationActiveState() throws {
        let region = try storedBeaconRegion(entityId: "inactive_diagnostic")
        isApplicationActive = false
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)

        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events.last?.beaconDiagnostic?.isAppActive, false)
    }

    func testDidStartMonitoringLogsButDoesntRequestState() {
        let region = CLCircularRegion()
        collector.locationManager(locationManager, didStartMonitoringFor: region)
        XCTAssertEqual(delegate.states.count, 1)

        guard let state = delegate.states.first else {
            return
        }

        switch state {
        case .didStartMonitoring(region):
            // pass
            break
        default:
            XCTFail("expected start, got \(state)")
        }

        XCTAssertEqual(locationManager.requestedRegions, [])
    }

    func testBackgroundBeaconMonitoringStartsOneBoundedScanForUnchangedRegions() throws {
        let beaconRegion = try storedBeaconRegion(entityId: "beacon_region")

        collector.startBackgroundBeaconMonitoring(in: [beaconRegion], manager: locationManager)
        collector.startBackgroundBeaconMonitoring(in: [beaconRegion], manager: locationManager)

        XCTAssertEqual(locationManager.startUpdatingLocationCount, 0)
        XCTAssertEqual(locationManager.startedRangingConstraints, [beaconRegion.beaconIdentityConstraint])
        XCTAssertEqual(backgroundExecution.beginCount, 1)
    }

    func testBackgroundBeaconMonitoringReconcilesChangedRegions() throws {
        let first = try storedBeaconRegion(entityId: "first")
        let second = try storedBeaconRegion(entityId: "second")

        collector.startBackgroundBeaconMonitoring(in: [first], manager: locationManager)
        collector.startBackgroundBeaconMonitoring(in: [second], manager: locationManager)

        XCTAssertEqual(locationManager.startedRangingConstraints, [
            first.beaconIdentityConstraint,
            second.beaconIdentityConstraint,
        ])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [first.beaconIdentityConstraint])
    }

    func testBackgroundBeaconMonitoringStopsAtBoundedTimeout() throws {
        let region = try storedBeaconRegion(entityId: "beacon_region")
        collector = makeCollector(
            opportunisticBeaconScanDuration: 0.01,
            backgroundExecution: backgroundExecution
        )
        collector.delegate = delegate

        collector.startBackgroundBeaconMonitoring(in: [region], manager: locationManager)
        scheduler.advance(by: 0.03)

        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
        XCTAssertEqual(backgroundExecution.endCount, 1)
    }

    func testSameBackgroundRegionsStartNewBoundedScanAfterTimeout() throws {
        let region = try storedBeaconRegion(entityId: "beacon_region")
        collector = makeCollector(
            opportunisticBeaconScanDuration: 0.01,
            backgroundExecution: backgroundExecution
        )
        collector.delegate = delegate

        collector.startBackgroundBeaconMonitoring(in: [region], manager: locationManager)
        scheduler.advance(by: 0.03)
        collector.startBackgroundBeaconMonitoring(in: [region], manager: locationManager)

        XCTAssertEqual(locationManager.startedRangingConstraints, [
            region.beaconIdentityConstraint,
            region.beaconIdentityConstraint,
        ])
        XCTAssertEqual(backgroundExecution.beginCount, 2)
    }

    func testStoppingBackgroundBeaconMonitoringStopsRangingWithoutChangingLocationConfiguration() throws {
        let beaconRegion = try storedBeaconRegion(entityId: "beacon_region")
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        locationManager.distanceFilter = 42
        locationManager.activityType = .fitness

        collector.startBackgroundBeaconMonitoring(in: [beaconRegion], manager: locationManager)
        collector.stopBackgroundBeaconMonitoring(manager: locationManager)

        XCTAssertEqual(locationManager.stopUpdatingLocationCount, 0)
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [beaconRegion.beaconIdentityConstraint])
        XCTAssertEqual(locationManager.desiredAccuracy, kCLLocationAccuracyHundredMeters)
        XCTAssertEqual(locationManager.distanceFilter, 42)
        XCTAssertEqual(locationManager.activityType, .fitness)
    }

    private func storedBeaconRegion(
        entityId: String,
        inRegion: Bool = false,
        uuid: UUID = UUID()
    ) throws -> CLBeaconRegion {
        let server = Server.fake()
        let zone = AppZone(
            entityId: entityId,
            serverIdentifier: server.identifier.rawValue,
            inRegion: inRegion,
            beaconUUID: uuid.uuidString
        )
        try database.write { db in
            try zone.save(db)
        }
        return try CLBeaconRegion(uuid: XCTUnwrap(UUID(uuidString: zone.beaconUUID!)), identifier: zone.identifier)
    }

    func testDidDetermineStateWithNoZoneInDatabase() {
        let region = CLCircularRegion()
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        XCTAssertEqual(delegate.events.count, 1)

        guard let event = delegate.events.first else {
            return
        }

        XCTAssertEqual(event.eventType, .region(region, .inside))
        XCTAssertNil(event.associatedZone)
    }

    func testDidDetermineStateWithZoneInDatabase() throws {
        let server = Server.fake()

        let region = CLCircularRegion(
            center: .init(latitude: 1.23, longitude: 4.56),
            radius: 20,
            identifier: AppZone.primaryKey(
                sourceIdentifier: "zone_identifier",
                serverIdentifier: server.identifier.rawValue
            )
        )
        let zone = AppZone(
            entityId: "zone_identifier",
            serverIdentifier: server.identifier.rawValue
        )

        try database.write { db in
            try zone.save(db)
        }

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        XCTAssertEqual(delegate.events.count, 1)

        guard let event = delegate.events.first else {
            return
        }

        XCTAssertEqual(event.eventType, .region(region, .inside))
        XCTAssertEqual(event.associatedZone, zone)
    }

    func testDidDetermineStateWithZoneInDatabaseForSmallRegionSplitIntoMultiple() throws {
        let server = Server.fake()
        let region = CLCircularRegion(
            center: .init(latitude: 1.23, longitude: 4.56),
            radius: 20,
            identifier: AppZone.primaryKey(
                sourceIdentifier: "zone_identifier",
                serverIdentifier: server.identifier.rawValue
            ) + "@100"
        )
        let zone = AppZone(
            entityId: "zone_identifier",
            serverIdentifier: server.identifier.rawValue
        )

        try database.write { db in
            try zone.save(db)
        }

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        XCTAssertEqual(delegate.events.count, 1)

        guard let event = delegate.events.first else {
            return
        }

        XCTAssertEqual(event.eventType, .region(region, .inside))
        XCTAssertEqual(event.associatedZone, zone)
    }

    func testBeaconEntryRequiresRangingConfirmation() {
        let region = CLBeaconRegion(uuid: UUID(), identifier: "beacon_region")

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)

        XCTAssertTrue(delegate.events.isEmpty)
        XCTAssertEqual(locationManager.startedRangingConstraints, [region.beaconIdentityConstraint])
    }

    func testForegroundScanStartsRangingForBeaconOutsideZone() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: false
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = CLBeaconRegion(uuid: UUID(), identifier: zone.identifier)

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)

        XCTAssertEqual(locationManager.startedRangingConstraints, [region.beaconIdentityConstraint])
    }

    func testForegroundScanKeepsRangingForBeaconAlreadyInsideZone() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: true
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = CLBeaconRegion(uuid: UUID(), identifier: zone.identifier)

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)

        XCTAssertEqual(locationManager.startedRangingConstraints, [region.beaconIdentityConstraint])
    }

    func testForegroundScanReconcilesChangedRegions() throws {
        let first = try storedBeaconRegion(entityId: "first")
        let second = try storedBeaconRegion(entityId: "second")

        collector.startForegroundBeaconScanning(in: [first], manager: locationManager)
        collector.startForegroundBeaconScanning(in: [second], manager: locationManager)

        XCTAssertEqual(locationManager.startedRangingConstraints, [
            first.beaconIdentityConstraint,
            second.beaconIdentityConstraint,
        ])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [first.beaconIdentityConstraint])
    }

    func testForegroundScanIgnoresCircularRegions() {
        let region = CLCircularRegion(
            center: .init(latitude: 1, longitude: 2),
            radius: 20,
            identifier: "circular"
        )

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)

        XCTAssertTrue(locationManager.startedRangingConstraints.isEmpty)
    }

    func testForegroundScanStopsWhenAppResignsActive() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: false
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = CLBeaconRegion(uuid: UUID(), identifier: zone.identifier)

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.stopForegroundBeaconScanning(manager: locationManager)

        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
    }

    func testStoppingForegroundScanPreservesOverlappingOpportunisticScan() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: false,
            beaconUUID: UUID().uuidString
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = try XCTUnwrap(zone.beaconRegion)
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)

        collector.startOpportunisticBeaconScanning(in: [region], manager: locationManager)
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.stopForegroundBeaconScanning(manager: locationManager)

        XCTAssertTrue(locationManager.stoppedRangingConstraints.isEmpty)

        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events, [
            .init(eventType: .region(region, .inside), associatedZone: zone),
        ])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
    }

    func testStoppingForegroundScanPreservesOpportunisticScanWithSharedConstraint() throws {
        let server = Server.fake()
        let uuid = UUID()
        let foregroundZone = AppZone(
            entityId: "foreground_beacon",
            serverIdentifier: server.identifier.rawValue,
            inRegion: false,
            beaconUUID: uuid.uuidString
        )
        let opportunisticZone = AppZone(
            entityId: "opportunistic_beacon",
            serverIdentifier: server.identifier.rawValue,
            inRegion: false,
            beaconUUID: uuid.uuidString
        )
        try database.write { db in
            try foregroundZone.save(db)
            try opportunisticZone.save(db)
        }
        let foregroundRegion = CLBeaconRegion(uuid: uuid, identifier: foregroundZone.identifier)
        let opportunisticRegion = CLBeaconRegion(uuid: uuid, identifier: opportunisticZone.identifier)
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)

        collector.startOpportunisticBeaconScanning(in: [opportunisticRegion], manager: locationManager)
        collector.startForegroundBeaconScanning(in: [foregroundRegion], manager: locationManager)
        collector.stopForegroundBeaconScanning(manager: locationManager)

        XCTAssertTrue(locationManager.stoppedRangingConstraints.isEmpty)

        collector.didRange(
            samples: [beacon],
            satisfying: foregroundRegion.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events, [
            .init(eventType: .region(opportunisticRegion, .inside), associatedZone: opportunisticZone),
        ])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [foregroundRegion.beaconIdentityConstraint])
    }

    func testForegroundScanCollectsEntryOnceUntilExit() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: false,
            beaconUUID: UUID().uuidString
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = try XCTUnwrap(zone.beaconRegion)
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events, [
            .init(eventType: .region(region, .inside), associatedZone: zone),
        ])
        XCTAssertTrue(locationManager.stoppedRangingConstraints.isEmpty)
    }

    func testForegroundAndPendingVerificationEmitOnlyOneEntry() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: false,
            beaconUUID: UUID().uuidString
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = try XCTUnwrap(zone.beaconRegion)
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events, [
            .init(eventType: .region(region, .inside), associatedZone: zone),
        ])
    }

    func testForegroundScanCanEnterAgainAfterExit() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: false,
            beaconUUID: UUID().uuidString
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = try XCTUnwrap(zone.beaconRegion)
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events, [
            .init(eventType: .region(region, .inside), associatedZone: zone),
            .init(eventType: .region(region, .outside), associatedZone: zone),
            .init(eventType: .region(region, .inside), associatedZone: zone),
        ])
    }

    func testBeaconEntryIsCollectedAfterRangingConfirmation() throws {
        let region = try storedBeaconRegion(entityId: "beacon_region")
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(
            delegate.events,
            [.init(eventType: .region(region, .inside), associatedZone: AppZone.zone(identifier: region.identifier))]
        )
        XCTAssertEqual(delegate.events.first?.beaconDiagnostic?.proximity, "near")
        XCTAssertEqual(delegate.events.first?.beaconDiagnostic?.rssi, -60)
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
    }

    func testBeaconEntryIgnoresUnusableRangingResult() {
        let region = CLBeaconRegion(uuid: UUID(), identifier: "beacon_region")
        let beacon = RangedBeaconSample(proximity: .unknown, rssi: 0)

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertTrue(delegate.events.isEmpty)
        XCTAssertTrue(locationManager.stoppedRangingConstraints.isEmpty)
    }

    func testFarBeaconCanBecomeNearDuringExtendedVerificationWindow() throws {
        let region = try storedBeaconRegion(entityId: "beacon_region")
        let farBeacon = RangedBeaconSample(proximity: .far, rssi: -85)
        let nearBeacon = RangedBeaconSample(proximity: .near, rssi: -55)
        collector = makeCollector(beaconVerificationTimeout: 0.1)
        collector.delegate = delegate

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(
            samples: [farBeacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        scheduler.advance(by: 0.05)
        collector.didRange(
            samples: [nearBeacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(
            delegate.events,
            [.init(eventType: .region(region, .inside), associatedZone: AppZone.zone(identifier: region.identifier))]
        )
    }

    func testStrongFarBeaconCreatesEntryWithoutWaitingForNearClassification() throws {
        let region = try storedBeaconRegion(entityId: "beacon_region")
        let beacon = RangedBeaconSample(proximity: .far, rssi: -82)

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(
            delegate.events,
            [.init(eventType: .region(region, .inside), associatedZone: AppZone.zone(identifier: region.identifier))]
        )
        XCTAssertEqual(delegate.events.first?.beaconDiagnostic?.proximity, "far")
        XCTAssertEqual(delegate.events.first?.beaconDiagnostic?.rssi, -82)
    }

    func testBeaconEntryKeepsBackgroundExecutionUntilVerified() throws {
        let region = try storedBeaconRegion(entityId: "beacon_region")
        let beacon = RangedBeaconSample(proximity: .near, rssi: -55)

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)

        XCTAssertEqual(backgroundExecution.beginCount, 1)
        XCTAssertEqual(backgroundExecution.endCount, 0)

        var leaseEndsAtDelivery: [Int] = []
        delegate.onDidCollect = { [weak backgroundExecution] _ in
            leaseEndsAtDelivery.append(backgroundExecution?.endCount ?? -1)
        }
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(leaseEndsAtDelivery, [0], "The scan lease must cover synchronous delegate handoff")
        XCTAssertEqual(backgroundExecution.endCount, 1)
        XCTAssertEqual(
            delegate.events,
            [.init(eventType: .region(region, .inside), associatedZone: AppZone.zone(identifier: region.identifier))]
        )
    }

    func testBackgroundExecutionExpirationLogsEveryDroppedPendingEntry() {
        let first = CLBeaconRegion(uuid: UUID(), identifier: "first_beacon_region")
        let second = CLBeaconRegion(uuid: UUID(), identifier: "second_beacon_region")

        collector.locationManager(locationManager, didDetermineState: .inside, for: first)
        collector.locationManager(locationManager, didDetermineState: .inside, for: second)
        backgroundExecution.expire()

        XCTAssertEqual(Set(locationManager.stoppedRangingConstraints), [
            first.beaconIdentityConstraint,
            second.beaconIdentityConstraint,
        ])
        XCTAssertEqual(backgroundExecution.endCount, 1)
        XCTAssertTrue(delegate.events.isEmpty)
        XCTAssertEqual(delegate.states.count, 2)
        for region in [first, second] {
            XCTAssertEqual(
                delegate.states.filter { state in
                    guard case let .didIgnore(event, reason) = state else { return false }
                    return event.eventType == .region(region, .inside) &&
                        (reason as? ZoneManagerIgnoreReason) == .beaconEntryBackgroundLeaseExpired
                }.count,
                1
            )
        }
    }

    func testBeaconEntryIsIgnoredWhenRangingTimesOut() {
        let region = CLBeaconRegion(uuid: UUID(), identifier: "beacon_region")
        let timeoutExpectation = expectation(description: "ranging timeout")
        collector = makeCollector(
            beaconVerificationTimeout: 0.01,
            backgroundExecution: backgroundExecution
        )
        delegate.onDidLog = { state in
            if case let .didIgnore(event, ZoneManagerIgnoreReason.beaconEntryNotVerified) = state,
               event.eventType == .region(region, .inside) {
                timeoutExpectation.fulfill()
            }
        }
        collector.delegate = delegate

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        scheduler.advance(by: 0.02)
        wait(for: [timeoutExpectation], timeout: 1)

        XCTAssertTrue(delegate.events.isEmpty)
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
        XCTAssertEqual(backgroundExecution.endCount, 1)
    }

    func testBeaconExitIsCollected() {
        let region = CLBeaconRegion(uuid: UUID(), identifier: "beacon_region")

        collector.locationManager(locationManager, didDetermineState: .outside, for: region)

        XCTAssertEqual(delegate.events, [.init(eventType: .region(region, .outside))])
    }

    func testBeaconExitCancelsPendingEntry() {
        let region = CLBeaconRegion(uuid: UUID(), identifier: "beacon_region")
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events, [.init(eventType: .region(region, .outside))])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
    }

    func testBeaconCanEnterAgainAfterExit() throws {
        let region = try storedBeaconRegion(entityId: "beacon_region")
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events, [
            .init(eventType: .region(region, .inside), associatedZone: AppZone.zone(identifier: region.identifier)),
            .init(eventType: .region(region, .outside), associatedZone: AppZone.zone(identifier: region.identifier)),
            .init(eventType: .region(region, .inside), associatedZone: AppZone.zone(identifier: region.identifier)),
        ])
    }

    func testDidUpdateLocations() {
        let locations = [
            CLLocation(latitude: 1.23, longitude: 4.56),
            CLLocation(latitude: 2.34, longitude: 5.67),
        ]

        collector.locationManager(locationManager, didUpdateLocations: locations)
        XCTAssertEqual(delegate.events.count, 1)

        guard let event = delegate.events.first else {
            return
        }

        XCTAssertEqual(event.eventType, .locationChange(locations))
        XCTAssertNil(event.associatedZone)
    }

    func testLocationUpdateDoesNotStartAdditionalBeaconScan() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: false
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = CLBeaconRegion(uuid: UUID(), identifier: zone.identifier)
        locationManager.overrideMonitoredRegions = [region]

        collector.locationManager(
            locationManager,
            didUpdateLocations: [CLLocation(latitude: 1.23, longitude: 4.56)]
        )

        XCTAssertTrue(locationManager.startedRangingConstraints.isEmpty)
        XCTAssertTrue(locationManager.monitoredRegionsReadsWereOnMainThread.isEmpty)
        XCTAssertEqual(backgroundExecution.beginCount, 0)
        XCTAssertEqual(delegate.events.count, 1)
    }

    func testLocationUpdateInsideZoneDoesNotStartAdditionalBeaconScan() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: true
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = CLBeaconRegion(uuid: UUID(), identifier: zone.identifier)
        locationManager.overrideMonitoredRegions = [region]

        collector.locationManager(
            locationManager,
            didUpdateLocations: [CLLocation(latitude: 1.23, longitude: 4.56)]
        )

        XCTAssertTrue(locationManager.startedRangingConstraints.isEmpty)
        XCTAssertTrue(locationManager.monitoredRegionsReadsWereOnMainThread.isEmpty)
        XCTAssertEqual(backgroundExecution.beginCount, 0)
        XCTAssertEqual(delegate.events.count, 1)
    }

    func testStoredInsideUsableSampleDoesNotRepeatEntry() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: true
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = CLBeaconRegion(uuid: UUID(), identifier: zone.identifier)
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)

        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertTrue(delegate.events.isEmpty)
        XCTAssertTrue(locationManager.stoppedRangingConstraints.isEmpty)
    }

    func testReconciliationRequiresMultipleEmptyBeaconSamplesForExit() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: true,
            beaconUUID: UUID().uuidString
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = try XCTUnwrap(zone.beaconRegion)
        collector = makeCollector(
            beaconExitReconciliationDuration: 0,
            beaconExitMinimumEmptySamples: 3
        )
        collector.delegate = delegate

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        delegate.events.removeAll()
        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)

        XCTAssertTrue(delegate.events.isEmpty)

        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)

        XCTAssertTrue(delegate.events.isEmpty, "Radio silence alone must not emit an exit")
        XCTAssertEqual(locationManager.requestedRegions, [region])
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        XCTAssertTrue(delegate.events.isEmpty, "An inside confirmation must not create a duplicate entry")
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        XCTAssertEqual(delegate.events, [
            .init(eventType: .region(region, .outside), associatedZone: zone),
        ])
    }

    func testReconciliationUsableSampleResetsEmptySampleCount() throws {
        let region = try storedBeaconRegion(entityId: "beacon_region", inRegion: true)
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)
        collector = makeCollector(
            beaconExitReconciliationDuration: 0,
            beaconExitMinimumEmptySamples: 3
        )
        collector.delegate = delegate

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        delegate.events.removeAll()
        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)

        XCTAssertTrue(delegate.events.isEmpty)
        XCTAssertTrue(locationManager.requestedRegions.isEmpty, "The usable sample must reset the empty streak")
    }

    func testWeakNonemptySamplesResetExitReconciliationWithoutCreatingExit() throws {
        let region = try storedBeaconRegion(entityId: "weak-samples", inRegion: true)
        collector = makeCollector(beaconExitReconciliationDuration: 0, beaconExitMinimumEmptySamples: 3)
        collector.delegate = delegate
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -60)],
            satisfying: region.beaconIdentityConstraint, manager: locationManager
        )
        delegate.events.removeAll()
        for proximity in [CLProximity.far, .unknown] {
            for _ in 0 ..< 2 {
                collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
            }
            for _ in 0 ..< 3 {
                collector.didRange(
                    samples: [.init(proximity: proximity, rssi: -95)],
                    satisfying: region.beaconIdentityConstraint, manager: locationManager
                )
            }
            XCTAssertTrue(delegate.events.isEmpty)
        }
        for _ in 0 ..< 2 {
            collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        }
        XCTAssertTrue(delegate.events.isEmpty)
        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        XCTAssertTrue(delegate.events.isEmpty, "Radio silence alone must not emit an exit")
        XCTAssertEqual(locationManager.requestedRegions, [region])
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        XCTAssertTrue(delegate.events.isEmpty, "An inside confirmation must not create a duplicate entry")
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        XCTAssertEqual(delegate.events.count, 1)
        XCTAssertEqual(delegate.events.first?.eventType, .region(region, .outside))
    }

    func testRealBackgroundAdapterDeniedLeasePreventsRanging() throws {
        var acquisitions = 0
        let execution = UIApplicationBeaconScanBackgroundExecution(
            beginTask: { _ in acquisitions += 1; return .invalid },
            endTask: { _ in XCTFail("An invalid lease must never be ended") }
        )
        collector = makeCollector(backgroundExecution: execution)
        collector.delegate = delegate
        let region = try storedBeaconRegion(entityId: "denied-lease")
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        XCTAssertEqual(acquisitions, 1)
        XCTAssertTrue(locationManager.startedRangingConstraints.isEmpty)
        XCTAssertTrue(delegate.events.isEmpty)
        execution.end()
        scheduler.advance(by: 30)
        XCTAssertTrue(delegate.events.isEmpty)
    }

    func testRealBackgroundAdapterEndsGrantedLeaseExactlyOnce() {
        var acquisitions = 0
        var expiration: (() -> Void)?
        var ended = [UIBackgroundTaskIdentifier]()
        let identifier = UIBackgroundTaskIdentifier(rawValue: 42)
        let execution = UIApplicationBeaconScanBackgroundExecution(
            beginTask: { handler in
                acquisitions += 1
                expiration = handler
                return identifier
            },
            endTask: { ended.append($0) }
        )
        var expirations = 0
        execution.begin { [weak execution] in expirations += 1; execution?.end() }
        execution.begin { XCTFail("A live lease cannot be replaced") }
        XCTAssertEqual(acquisitions, 1)
        expiration?()
        execution.end()
        XCTAssertEqual(expirations, 1)
        XCTAssertEqual(ended, [identifier])
    }

    func testFarBeaconDoesNotCreateEntry() throws {
        let region = try storedBeaconRegion(entityId: "beacon_region")
        let beacon = RangedBeaconSample(proximity: .far, rssi: -90)

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertTrue(delegate.events.isEmpty)
    }

    func testStoredInsideZoneDoesNotCreateExitWithoutCurrentEntrySample() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: true
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = CLBeaconRegion(uuid: UUID(), identifier: zone.identifier)
        let beacon = RangedBeaconSample(proximity: .far, rssi: -90)
        collector = makeCollector(
            beaconExitReconciliationDuration: 0,
            beaconExitMinimumEmptySamples: 3
        )
        collector.delegate = delegate

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        for _ in 0 ..< 3 {
            collector.didRange(
                samples: [beacon],
                satisfying: region.beaconIdentityConstraint,
                manager: locationManager
            )
        }

        XCTAssertTrue(delegate.events.isEmpty)
    }

    func testStoredInsideZoneAcceptsCurrentSampleWithoutDuplicateEntryThenAllowsExit() throws {
        let region = try storedBeaconRegion(entityId: "beacon_region", inRegion: true)
        let sample = RangedBeaconSample(proximity: .near, rssi: -60)
        collector = makeCollector(
            beaconExitReconciliationDuration: 0,
            beaconExitMinimumEmptySamples: 3,
            backgroundExecution: backgroundExecution
        )
        collector.delegate = delegate

        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [sample],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertTrue(delegate.events.isEmpty)

        for _ in 0 ..< 3 {
            collector.didRange(
                samples: [],
                satisfying: region.beaconIdentityConstraint,
                manager: locationManager
            )
        }

        XCTAssertTrue(delegate.events.isEmpty, "Radio silence alone must not emit an exit")
        XCTAssertEqual(locationManager.requestedRegions, [region])
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        XCTAssertTrue(delegate.events.isEmpty, "An inside confirmation must not create a duplicate entry")
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        XCTAssertEqual(delegate.events, [
            .init(eventType: .region(region, .outside), associatedZone: AppZone.zone(identifier: region.identifier)),
        ])
    }

    func testOpportunisticScanCollectsEntryAndStopsRanging() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: false,
            beaconUUID: UUID().uuidString
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = try XCTUnwrap(zone.beaconRegion)
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)

        collector.startOpportunisticBeaconScanning(in: [region], manager: locationManager)

        XCTAssertEqual(backgroundExecution.beginCount, 1)
        XCTAssertEqual(backgroundExecution.endCount, 0)

        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events, [
            .init(eventType: .region(region, .inside), associatedZone: zone),
        ])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
        XCTAssertEqual(backgroundExecution.endCount, 1)
    }

    func testOpportunisticEntryRemainsLatchedAcrossForegroundHandoff() throws {
        let region = try storedBeaconRegion(entityId: "opportunistic_handoff")
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)

        collector.startOpportunisticBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .inside)])
        XCTAssertFalse(try XCTUnwrap(AppZone.zone(identifier: region.identifier)).inRegion)

        // The collector delegate does not run the asynchronous processor, so the stored row
        // deliberately remains outside while ownership moves to foreground ranging.
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .inside)])
        XCTAssertFalse(try XCTUnwrap(AppZone.zone(identifier: region.identifier)).inRegion)
        collector.stopForegroundBeaconScanning(manager: locationManager)
    }

    func testRepeatedInsideAfterPendingAndOpportunisticOwnersFinishDoesNotDuplicateEntry() throws {
        let region = try storedBeaconRegion(entityId: "overlapping_entry_owners")
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.startOpportunisticBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .inside)])
        XCTAssertFalse(try XCTUnwrap(AppZone.zone(identifier: region.identifier)).inRegion)

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(
            samples: [beacon],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .inside)])
        XCTAssertFalse(try XCTUnwrap(AppZone.zone(identifier: region.identifier)).inRegion)
    }

    func testBeaconEntryCanBeCollectedAgainAfterOneShotProcessorRejection() throws {
        let previousSingleShotQuery = Current.isPerformingSingleShotLocationQuery
        defer { Current.isPerformingSingleShotLocationQuery = previousSingleShotQuery }
        let region = try storedBeaconRegion(entityId: "one_shot_retry")
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)

        let rejectedEntry = try XCTUnwrap(delegate.events.first)
        XCTAssertEqual(delegate.events.count, 1)
        Current.isPerformingSingleShotLocationQuery = true
        collector.rearmBeaconEntryAfterIgnoredEvent(rejectedEntry, reason: .duringOneShot)

        for _ in 0 ..< 3 {
            collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        }
        XCTAssertEqual(delegate.events.count, 1, "A retry must stay latched while one-shot work is active")

        Current.isPerformingSingleShotLocationQuery = false
        collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)

        XCTAssertEqual(delegate.events.count, 2)
        XCTAssertTrue(delegate.events.allSatisfy { $0.eventType == .region(region, .inside) })
        XCTAssertFalse(try XCTUnwrap(AppZone.zone(identifier: region.identifier)).inRegion)
        collector.stopForegroundBeaconScanning(manager: locationManager)
    }

    func testSSIDRejectedBeaconRearmsOnlyAfterLeavingFilteredNetwork() throws {
        let previousNetworkState = Current.connectivity.lastKnownNetworkState()
        defer { Current.connectivity.updateLastKnownNetworkState(previousNetworkState) }
        let server = Server.fake()
        let zone = AppZone(
            entityId: "ssid_filtered_beacon",
            serverIdentifier: server.identifier.rawValue,
            beaconUUID: UUID().uuidString,
            ssidFilter: ["FilteredWiFi"]
        )
        try database.write { try zone.save($0) }
        let region = try XCTUnwrap(zone.beaconRegion)
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        let rejectedEntry = try XCTUnwrap(delegate.events.first)
        Current.connectivity.updateLastKnownNetworkState(NetworkState(ssid: "FilteredWiFi"))
        collector.rearmBeaconEntryAfterIgnoredEvent(rejectedEntry, reason: .ignoredSSID("FilteredWiFi"))

        collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        XCTAssertEqual(delegate.events.count, 1, "A filtered-network sample must not spin retries")

        Current.connectivity.updateLastKnownNetworkState(NetworkState(ssid: "OtherWiFi"))
        collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        XCTAssertEqual(delegate.events.count, 2)
        XCTAssertEqual(delegate.events.last?.eventType, .region(region, .inside))
        collector.stopForegroundBeaconScanning(manager: locationManager)
    }

    func testSSIDRejectedBeaconRearmsAfterLeavingWiFi() throws {
        let previousNetworkState = Current.connectivity.lastKnownNetworkState()
        defer { Current.connectivity.updateLastKnownNetworkState(previousNetworkState) }
        let region = try storedBeaconRegion(entityId: "ssid_to_cellular")
        var zone = try XCTUnwrap(AppZone.zone(identifier: region.identifier))
        zone.ssidFilter = ["FilteredWiFi"]
        try database.write { try zone.save($0) }
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        defer { collector.stopForegroundBeaconScanning(manager: locationManager) }
        collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        let rejectedEntry = try XCTUnwrap(delegate.events.first)
        Current.connectivity.updateLastKnownNetworkState(NetworkState(ssid: "FilteredWiFi"))
        collector.rearmBeaconEntryAfterIgnoredEvent(rejectedEntry, reason: .ignoredSSID("FilteredWiFi"))
        collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        XCTAssertEqual(delegate.events.count, 1)

        Current.connectivity.updateLastKnownNetworkState(NetworkState())
        collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        XCTAssertEqual(delegate.events.count, 2, "No Wi-Fi is not a filtered network")
        collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        XCTAssertEqual(delegate.events.count, 2, "The retry must remain latched pending processor completion")
    }

    func testOneShotRetryDoesNotLeakAcrossExitAndReentry() throws {
        try assertRetryDoesNotLeakAcrossExitAndReentry(reason: .duringOneShot)
    }

    func testSSIDRetryDoesNotLeakAcrossExitAndReentry() throws {
        try assertRetryDoesNotLeakAcrossExitAndReentry(reason: .ignoredSSID("FilteredWiFi"))
    }

    private func assertRetryDoesNotLeakAcrossExitAndReentry(reason: ZoneManagerIgnoreReason) throws {
        let previousSingleShotQuery = Current.isPerformingSingleShotLocationQuery
        let previousNetworkState = Current.connectivity.lastKnownNetworkState()
        defer {
            Current.isPerformingSingleShotLocationQuery = previousSingleShotQuery
            Current.connectivity.updateLastKnownNetworkState(previousNetworkState)
        }
        let region = try storedBeaconRegion(entityId: "retry_generation")
        let beacon = RangedBeaconSample(proximity: .near, rssi: -60)
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        defer { collector.stopForegroundBeaconScanning(manager: locationManager) }
        collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        let rejectedEntry = try XCTUnwrap(delegate.events.first)
        collector.rearmBeaconEntryAfterIgnoredEvent(rejectedEntry, reason: reason)
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .inside), .region(region, .outside)])

        Current.isPerformingSingleShotLocationQuery = false
        Current.connectivity.updateLastKnownNetworkState(NetworkState(ssid: "OtherWiFi"))
        // Foreground ranging can detect re-entry before Core Location reports inside.
        collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        XCTAssertEqual(delegate.events.count, 3)
        // Leave the real row outside to model the new processor's suspended SSID lookup.
        XCTAssertFalse(try XCTUnwrap(AppZone.zone(identifier: region.identifier)).inRegion)
        collector.didRange(samples: [beacon], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        XCTAssertEqual(delegate.events.count, 3, "A previous generation's retry must not duplicate the new entry")
    }

    func testOpportunisticScanTimesOut() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: false
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = CLBeaconRegion(uuid: UUID(), identifier: zone.identifier)
        collector = makeCollector(opportunisticBeaconScanDuration: 0.01)
        collector.delegate = delegate

        collector.startOpportunisticBeaconScanning(in: [region], manager: locationManager)
        scheduler.advance(by: 0.02)

        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
        XCTAssertTrue(delegate.events.isEmpty)
    }

    func testOpportunisticScanTimeoutReconcilesStaleInsideState() throws {
        let server = Server.fake()
        let zone = AppZone(
            entityId: "beacon_region",
            serverIdentifier: server.identifier.rawValue,
            inRegion: true
        )
        try database.write { db in
            try zone.save(db)
        }
        let region = CLBeaconRegion(uuid: UUID(), identifier: zone.identifier)
        locationManager.overrideMonitoredRegions = [region]
        collector = makeCollector(
            opportunisticBeaconScanDuration: 0.02,
            beaconExitReconciliationDuration: 0.01,
            beaconExitMinimumEmptySamples: 3
        )
        collector.delegate = delegate

        collector.startOpportunisticBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        scheduler.advance(by: 0.04)

        XCTAssertTrue(delegate.events.isEmpty)
        XCTAssertEqual(locationManager.requestedRegions, [])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
    }

    func testOpportunisticScanAcquiresLeaseBeforeStartingRanging() throws {
        let region = try storedBeaconRegion(entityId: "lease_order")
        locationManager.onStartRanging = { [backgroundExecution] in
            XCTAssertEqual(backgroundExecution?.beginCount, 1)
            XCTAssertEqual(backgroundExecution?.endCount, 0)
        }

        collector.startOpportunisticBeaconScanning(in: [region], manager: locationManager)

        XCTAssertEqual(locationManager.startedRangingConstraints, [region.beaconIdentityConstraint])
        backgroundExecution.expire()
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
        XCTAssertEqual(backgroundExecution.endCount, 1)
    }

    func testImmediateLeaseExpirationDoesNotStartPendingRanging() {
        let region = CLBeaconRegion(uuid: UUID(), identifier: "expired_pending_lease")
        backgroundExecution.expiresOnBegin = true

        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        scheduler.advance(by: 30)

        XCTAssertTrue(locationManager.startedRangingConstraints.isEmpty)
        XCTAssertEqual(backgroundExecution.endCount, 1)
        XCTAssertTrue(delegate.events.isEmpty)
    }

    func testImmediateLeaseExpirationDoesNotStartOpportunisticRanging() throws {
        let region = try storedBeaconRegion(entityId: "expired_lease")
        backgroundExecution.expiresOnBegin = true

        collector.startOpportunisticBeaconScanning(in: [region], manager: locationManager)
        scheduler.advance(by: 30)

        XCTAssertTrue(locationManager.startedRangingConstraints.isEmpty)
        XCTAssertEqual(backgroundExecution.beginCount, 1)
        XCTAssertEqual(backgroundExecution.endCount, 1)
        XCTAssertTrue(delegate.events.isEmpty)
    }

    func testReplacedScanIsNotStoppedByPreviousTimeout() throws {
        let first = try storedBeaconRegion(entityId: "first_window")
        let second = try storedBeaconRegion(entityId: "second_window")
        collector.startOpportunisticBeaconScanning(in: [first], manager: locationManager)
        scheduler.advance(by: 10)
        collector.startOpportunisticBeaconScanning(in: [second], manager: locationManager)
        locationManager.stoppedRangingConstraints.removeAll()

        scheduler.advance(by: 15)
        XCTAssertTrue(locationManager.stoppedRangingConstraints.isEmpty)
        XCTAssertEqual(backgroundExecution.endCount, 1)

        scheduler.advance(by: 10)
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [second.beaconIdentityConstraint])
        XCTAssertEqual(backgroundExecution.endCount, 2)
    }

    func testOpportunisticScanWithoutBeaconsDoesNotAcquireLease() {
        collector.startOpportunisticBeaconScanning(in: [CLCircularRegion()], manager: locationManager)

        XCTAssertEqual(backgroundExecution.beginCount, 0)
        XCTAssertTrue(locationManager.startedRangingConstraints.isEmpty)
    }

    func testSuccessfulSampleCancelsScheduledRetryAndVerificationTimeout() throws {
        let region = try storedBeaconRegion(entityId: "retry_success")
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.locationManager(
            locationManager,
            didFailRangingFor: region.beaconIdentityConstraint,
            error: TestError.anyError
        )
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        let logCount = delegate.states.count
        scheduler.advance(by: 30)

        XCTAssertEqual(locationManager.startedRangingConstraints, [region.beaconIdentityConstraint])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
        XCTAssertEqual(delegate.events.count, 1)
        XCTAssertEqual(delegate.states.count, logCount)
        XCTAssertEqual(backgroundExecution.endCount, 1)
    }

    func testReconciliationWaitsForElapsedDurationAsWellAsEmptySamples() throws {
        let region = try storedBeaconRegion(entityId: "elapsed_exit", inRegion: true)
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        for _ in 0 ..< 3 {
            collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        }
        scheduler.advance(by: 7)
        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        XCTAssertTrue(delegate.events.isEmpty)

        scheduler.advance(by: 1)
        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        XCTAssertTrue(delegate.events.isEmpty, "Radio silence alone must not emit an exit")
        XCTAssertEqual(locationManager.requestedRegions, [region])
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        XCTAssertTrue(delegate.events.isEmpty, "An inside confirmation must not create a duplicate entry")
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .outside)])
    }

    func testDefaultClockUsesCurrentDateForExitConfirmationThreshold() throws {
        let previousDate = Current.date
        var now = Date(timeIntervalSince1970: 1000)
        Current.date = { now }
        defer { Current.date = previousDate }
        collector = ZoneManagerCollectorImpl(backgroundExecution: backgroundExecution, schedule: { _, _ in })
        collector.delegate = delegate
        let region = try storedBeaconRegion(entityId: "default_clock", inRegion: true)
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        for _ in 0 ..< 3 {
            collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        }
        XCTAssertTrue(locationManager.requestedRegions.isEmpty)
        now = now.addingTimeInterval(8)
        collector.didRange(samples: [], satisfying: region.beaconIdentityConstraint, manager: locationManager)
        XCTAssertEqual(locationManager.requestedRegions, [region])
        XCTAssertTrue(delegate.events.isEmpty)
    }

    func testPendingSampleIsRejectedAfterGlobalZoneSourceIsDisabled() throws {
        let region = try storedBeaconRegion(entityId: "disabled_source")
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.startBackgroundBeaconMonitoring(in: [region], manager: locationManager)
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        Current.settingsStore.locationSources.zone = false
        collector.stopForegroundBeaconScanning(manager: locationManager)
        collector.stopBackgroundBeaconMonitoring(manager: locationManager)
        XCTAssertTrue(try XCTUnwrap(AppZone.zone(identifier: region.identifier)).trackingEnabled)
        XCTAssertTrue(locationManager.stoppedRangingConstraints.isEmpty, "Pending verification still owns ranging")

        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        scheduler.advance(by: 30)

        XCTAssertTrue(delegate.events.isEmpty)
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
        XCTAssertEqual(backgroundExecution.endCount, 1)

        Current.settingsStore.locationSources.zone = true
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .inside)])
    }

    func testGlobalZoneDisableRejectsSampleBeforeOwnersAreReconciled() throws {
        let region = try storedBeaconRegion(entityId: "disabled_before_reconcile")
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.startOpportunisticBeaconScanning(in: [region], manager: locationManager)
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        Current.settingsStore.locationSources.zone = false
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertTrue(delegate.events.isEmpty)

        Current.settingsStore.locationSources.zone = true
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .inside)])
    }

    func testForegroundRestartPreservesPendingExitEvidence() throws {
        let region = try storedBeaconRegion(entityId: "stopped_exit", inRegion: true)
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        collector.stopForegroundBeaconScanning(manager: locationManager)
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .outside), .region(region, .inside)])
        var zone = try XCTUnwrap(AppZone.zone(identifier: region.identifier))
        zone.inRegion = false
        try database.write { try zone.save($0) }
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .outside), .region(region, .inside)])
    }

    func testObservedExitDoesNotCarryAcrossChangedBeaconDefinition() throws {
        let region = try storedBeaconRegion(entityId: "changed_exit", inRegion: true)
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        var zone = try XCTUnwrap(AppZone.zone(identifier: region.identifier))
        zone.beaconUUID = UUID().uuidString
        try database.write { try zone.save($0) }
        let replacement = try XCTUnwrap(zone.beaconRegion)
        collector.startForegroundBeaconScanning(in: [replacement], manager: locationManager)
        // A late outside callback for the former definition must not mark the replacement outside.
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: replacement.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .outside)])
    }

    func testPendingOnlyReentryBeforeAndAfterExitPersistence() throws {
        for persistExitFirst in [false, true] {
            let region = try storedBeaconRegion(entityId: "pending_only_\(persistExitFirst)", inRegion: true)
            collector.locationManager(locationManager, didDetermineState: .outside, for: region)
            var zone = try XCTUnwrap(AppZone.zone(identifier: region.identifier))
            if persistExitFirst {
                zone.inRegion = false
                try database.write { try zone.save($0) }
            }
            collector.locationManager(locationManager, didDetermineState: .inside, for: region)
            collector.didRange(
                samples: [.init(proximity: .near, rssi: -55)],
                satisfying: region.beaconIdentityConstraint,
                manager: locationManager
            )
            XCTAssertEqual(delegate.events.suffix(2).map(\.eventType), [
                .region(region, .outside), .region(region, .inside),
            ])
            let eventCount = delegate.events.count
            zone.inRegion = false
            try database.write { try zone.save($0) }
            collector.locationManager(locationManager, didDetermineState: .inside, for: region)
            collector.didRange(
                samples: [.init(proximity: .near, rssi: -55)],
                satisfying: region.beaconIdentityConstraint,
                manager: locationManager
            )
            XCTAssertEqual(delegate.events.count, eventCount, "The accepted reentry remains latched")
        }
    }

    func testForegroundReentryBeforeAndAfterPendingExitIsPersisted() throws {
        let region = try storedBeaconRegion(entityId: "pending_exit", inRegion: true)
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertTrue(delegate.events.isEmpty, "An already persisted entry is not repeated")
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)

        // Hold the exit write until after a new usable sample, as the async processor can do.
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .outside), .region(region, .inside)])
        var zone = try XCTUnwrap(AppZone.zone(identifier: region.identifier))
        XCTAssertTrue(zone.inRegion)
        zone.inRegion = false
        try database.write { try zone.save($0) }
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(region, .outside), .region(region, .inside)])

        zone.inRegion = true
        try database.write { try zone.save($0) }
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        zone.inRegion = false
        try database.write { try zone.save($0) }
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertEqual(delegate.events.map(\.eventType), [
            .region(region, .outside), .region(region, .inside),
            .region(region, .outside), .region(region, .inside),
        ])
    }

    func testForegroundScanUsesUpdatedStoredStateForReentry() throws {
        let region = try storedBeaconRegion(entityId: "reentry", inRegion: true)
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        collector.locationManager(locationManager, didDetermineState: .outside, for: region)
        var zone = try XCTUnwrap(AppZone.zone(identifier: region.identifier))
        zone.inRegion = false
        try database.write { try zone.save($0) }
        delegate.events.removeAll()

        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertEqual(delegate.events, [.init(eventType: .region(region, .inside), associatedZone: zone)])
    }

    func testForegroundScanDoesNotRepeatEntryPersistedAfterScanStarted() throws {
        let region = try storedBeaconRegion(entityId: "updated_inside")
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        var zone = try XCTUnwrap(AppZone.zone(identifier: region.identifier))
        zone.inRegion = true
        try database.write { try zone.save($0) }

        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertTrue(delegate.events.isEmpty)
    }

    func testForegroundScanDoesNotEmitForDeletedZone() throws {
        let region = try storedBeaconRegion(entityId: "deleted_zone")
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        let zone = try XCTUnwrap(AppZone.zone(identifier: region.identifier))
        _ = try database.write { try zone.delete($0) }

        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )

        XCTAssertTrue(delegate.events.isEmpty)
    }

    func testUnknownBeaconDoesNotEmitOrSuppressEntryAfterZoneIsCreated() throws {
        let region = try storedBeaconRegion(entityId: "unknown_then_created")
        let zone = try XCTUnwrap(AppZone.zone(identifier: region.identifier))
        _ = try database.write { try zone.delete($0) }
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertTrue(delegate.events.isEmpty)

        try database.write { try zone.save($0) }
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertEqual(delegate.events, [.init(eventType: .region(region, .inside), associatedZone: zone)])
    }

    func testDeletedForegroundZoneDoesNotSuppressEntryAfterRestoration() throws {
        let region = try storedBeaconRegion(entityId: "deleted_restored")
        let zone = try XCTUnwrap(AppZone.zone(identifier: region.identifier))
        collector.startForegroundBeaconScanning(in: [region], manager: locationManager)
        _ = try database.write { try zone.delete($0) }
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertTrue(delegate.events.isEmpty)
        try database.write { try zone.save($0) }
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: region.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertEqual(delegate.events, [.init(eventType: .region(region, .inside), associatedZone: zone)])
    }

    func testOpportunisticScanAddsDifferentBeaconWhileForegroundScanIsActive() throws {
        let foreground = try storedBeaconRegion(entityId: "continuous")
        let opportunistic = try storedBeaconRegion(entityId: "bounded")
        collector.startForegroundBeaconScanning(in: [foreground], manager: locationManager)
        collector.startOpportunisticBeaconScanning(in: [foreground, opportunistic], manager: locationManager)
        XCTAssertEqual(Set(locationManager.startedRangingConstraints), [
            foreground.beaconIdentityConstraint, opportunistic.beaconIdentityConstraint,
        ])
        XCTAssertEqual(locationManager.startedRangingConstraints.count, 2)
        scheduler.advance(by: 25)
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [opportunistic.beaconIdentityConstraint])
        collector.stopForegroundBeaconScanning(manager: locationManager)
        XCTAssertEqual(locationManager.stoppedRangingConstraints.last, foreground.beaconIdentityConstraint)
    }

    func testRepeatedLocationUpdatesDoNotExtendActiveScanWindow() throws {
        let region = try storedBeaconRegion(entityId: "bounded_updates")
        locationManager.overrideMonitoredRegions = [region]
        collector.startOpportunisticBeaconScanning(in: [region], manager: locationManager)
        for _ in 0 ..< 4 {
            scheduler.advance(by: 5)
            collector.locationManager(locationManager, didUpdateLocations: [])
        }
        XCTAssertEqual(locationManager.startedRangingConstraints, [region.beaconIdentityConstraint])
        XCTAssertEqual(backgroundExecution.beginCount, 1)
        scheduler.advance(by: 5)
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
        XCTAssertEqual(backgroundExecution.endCount, 1)
    }

    func testChangedConstraintCancelsOldPendingSampleAndRetry() throws {
        let oldRegion = try storedBeaconRegion(entityId: "changed_constraint")
        collector.startForegroundBeaconScanning(in: [oldRegion], manager: locationManager)
        collector.locationManager(locationManager, didDetermineState: .inside, for: oldRegion)
        collector.locationManager(
            locationManager, didFailRangingFor: oldRegion.beaconIdentityConstraint,
            error: TestError.anyError
        )
        var zone = try XCTUnwrap(AppZone.zone(identifier: oldRegion.identifier))
        let newUUID = UUID()
        zone.beaconUUID = newUUID.uuidString
        try database.write { try zone.save($0) }
        let newRegion = CLBeaconRegion(uuid: newUUID, identifier: oldRegion.identifier)
        collector.startForegroundBeaconScanning(in: [newRegion], manager: locationManager)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: oldRegion.beaconIdentityConstraint,
            manager: locationManager
        )
        scheduler.advance(by: 25)
        XCTAssertTrue(delegate.events.isEmpty)
        XCTAssertEqual(locationManager.startedRangingConstraints, [
            oldRegion.beaconIdentityConstraint, newRegion.beaconIdentityConstraint,
        ])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [oldRegion.beaconIdentityConstraint])
        XCTAssertEqual(backgroundExecution.endCount, 1)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: newRegion.beaconIdentityConstraint,
            manager: locationManager
        )
        XCTAssertEqual(delegate.events, [.init(eventType: .region(newRegion, .inside), associatedZone: zone)])
    }

    func testStalePendingAndOpportunisticSamplesRequireCurrentBeaconDefinition() throws {
        for pending in [true, false] {
            let oldRegion = try storedBeaconRegion(entityId: pending ? "pending_stale" : "bounded_stale")
            if pending {
                collector.locationManager(locationManager, didDetermineState: .inside, for: oldRegion)
            } else {
                collector.startOpportunisticBeaconScanning(in: [oldRegion], manager: locationManager)
            }
            var zone = try XCTUnwrap(AppZone.zone(identifier: oldRegion.identifier))
            zone.beaconUUID = UUID().uuidString
            try database.write { try zone.save($0) }
            let previousCount = delegate.events.count
            collector.didRange(
                samples: [.init(proximity: .near, rssi: -55)],
                satisfying: oldRegion.beaconIdentityConstraint, manager: locationManager
            )
            XCTAssertEqual(delegate.events.count, previousCount)
            let newRegion = try XCTUnwrap(zone.beaconRegion)
            collector.startForegroundBeaconScanning(in: [newRegion], manager: locationManager)
            collector.didRange(
                samples: [.init(proximity: .near, rssi: -55)],
                satisfying: newRegion.beaconIdentityConstraint, manager: locationManager
            )
            XCTAssertEqual(delegate.events.count, previousCount + 1)
            XCTAssertEqual(delegate.events.last?.eventType, .region(newRegion, .inside))
            collector.stopForegroundBeaconScanning(manager: locationManager)
            collector.stopBackgroundBeaconMonitoring(manager: locationManager)
        }
    }

    func testStaleInsideCallbackPreservesReplacementPendingEntry() throws {
        try assertStaleCallbackPreservesReplacement(pending: true, staleState: .inside)
    }

    func testStaleOutsideCallbackPreservesReplacementPendingEntry() throws {
        try assertStaleCallbackPreservesReplacement(pending: true, staleState: .outside)
    }

    func testStaleInsideCallbackPreservesReplacementOpportunisticEntry() throws {
        try assertStaleCallbackPreservesReplacement(pending: false, staleState: .inside)
    }

    func testStaleOutsideCallbackPreservesReplacementOpportunisticEntry() throws {
        try assertStaleCallbackPreservesReplacement(pending: false, staleState: .outside)
    }

    func testStaleInsideCallbackDoesNotExtendReplacementPendingDeadline() throws {
        try assertStaleCallbackPreservesReplacement(pending: true, staleState: .inside, verifyWithSample: false)
    }

    func testStaleInsideCallbackDoesNotExtendReplacementOpportunisticDeadline() throws {
        try assertStaleCallbackPreservesReplacement(pending: false, staleState: .inside, verifyWithSample: false)
    }

    private func assertStaleCallbackPreservesReplacement(
        pending: Bool,
        staleState: CLRegionState,
        verifyWithSample: Bool = true
    ) throws {
        let oldRegion = try storedBeaconRegion(entityId: "stale_callback")
        if pending {
            collector.locationManager(locationManager, didDetermineState: .inside, for: oldRegion)
        } else {
            collector.startOpportunisticBeaconScanning(in: [oldRegion], manager: locationManager)
        }
        scheduler.advance(by: 20)
        var zone = try XCTUnwrap(AppZone.zone(identifier: oldRegion.identifier))
        zone.beaconUUID = UUID().uuidString
        try database.write { try zone.save($0) }
        let replacement = try XCTUnwrap(zone.beaconRegion)
        if pending {
            collector.locationManager(locationManager, didDetermineState: .inside, for: replacement)
        } else {
            collector.startOpportunisticBeaconScanning(in: [replacement], manager: locationManager)
        }
        let leaseEndCount = backgroundExecution.endCount
        scheduler.advance(by: 4)
        collector.locationManager(locationManager, didDetermineState: staleState, for: oldRegion)
        XCTAssertTrue(delegate.events.isEmpty)
        XCTAssertEqual(locationManager.startedRangingConstraints, [
            oldRegion.beaconIdentityConstraint, replacement.beaconIdentityConstraint,
        ])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [oldRegion.beaconIdentityConstraint])
        XCTAssertEqual(backgroundExecution.endCount, leaseEndCount)
        // Cross the old owner's deadline while the replacement still owns its lease.
        scheduler.advance(by: 1)
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [oldRegion.beaconIdentityConstraint])
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: oldRegion.beaconIdentityConstraint, manager: locationManager
        )
        XCTAssertTrue(delegate.events.isEmpty)
        if !verifyWithSample {
            scheduler.advance(by: 19)
            XCTAssertEqual(locationManager.stoppedRangingConstraints, [oldRegion.beaconIdentityConstraint])
            XCTAssertEqual(backgroundExecution.endCount, leaseEndCount)
            scheduler.advance(by: 1)
            XCTAssertEqual(locationManager.stoppedRangingConstraints, [
                oldRegion.beaconIdentityConstraint, replacement.beaconIdentityConstraint,
            ])
            XCTAssertEqual(backgroundExecution.endCount, leaseEndCount + 1)
            XCTAssertTrue(delegate.events.isEmpty)
            return
        }
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: replacement.beaconIdentityConstraint, manager: locationManager
        )
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(replacement, .inside)])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [
            oldRegion.beaconIdentityConstraint, replacement.beaconIdentityConstraint,
        ])
        XCTAssertEqual(backgroundExecution.endCount, leaseEndCount + 1)
        scheduler.advance(by: 25)
        XCTAssertEqual(delegate.events.count, 1)
        XCTAssertEqual(locationManager.startedRangingConstraints.count, 2)
        XCTAssertEqual(locationManager.stoppedRangingConstraints.count, 2)
        XCTAssertEqual(backgroundExecution.endCount, leaseEndCount + 1)
    }

    func testStaleOutsideCallbackDoesNotClearReplacementForegroundInsideState() throws {
        let oldRegion = try storedBeaconRegion(entityId: "replacement_foreground")
        collector.startForegroundBeaconScanning(in: [oldRegion], manager: locationManager)
        var zone = try XCTUnwrap(AppZone.zone(identifier: oldRegion.identifier))
        zone.beaconUUID = UUID().uuidString
        try database.write { try zone.save($0) }
        let replacement = try XCTUnwrap(zone.beaconRegion)
        collector.startForegroundBeaconScanning(in: [replacement], manager: locationManager)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: replacement.beaconIdentityConstraint, manager: locationManager
        )
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(replacement, .inside)])
        // The processor has not persisted the entry yet; only the collector's latch prevents a duplicate.
        collector.locationManager(locationManager, didDetermineState: .outside, for: oldRegion)
        collector.didRange(
            samples: [.init(proximity: .near, rssi: -55)],
            satisfying: replacement.beaconIdentityConstraint, manager: locationManager
        )
        XCTAssertEqual(delegate.events.map(\.eventType), [.region(replacement, .inside)])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [oldRegion.beaconIdentityConstraint])
        collector.stopForegroundBeaconScanning(manager: locationManager)
    }

    func testRepeatedInsideCallbacksKeepOriginalVerificationDeadline() throws {
        let region = try storedBeaconRegion(entityId: "repeated_inside")
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        scheduler.advance(by: 20)
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        scheduler.advance(by: 5)
        XCTAssertEqual(locationManager.startedRangingConstraints, [region.beaconIdentityConstraint])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [region.beaconIdentityConstraint])
        XCTAssertEqual(backgroundExecution.beginCount, 1)
        XCTAssertEqual(backgroundExecution.endCount, 1)
        scheduler.advance(by: 15)
        // A new callback after expiry may own a new bounded verification, not extend the old one.
        collector.locationManager(locationManager, didDetermineState: .inside, for: region)
        scheduler.advance(by: 25)
        XCTAssertEqual(locationManager.startedRangingConstraints.count, 2)
        XCTAssertEqual(locationManager.stoppedRangingConstraints.count, 2)
        XCTAssertEqual(backgroundExecution.endCount, 2)
        XCTAssertTrue(delegate.events.isEmpty)
    }

    func testChangedInsideConstraintGetsNewDeadlineAndCancelsOldTimeout() throws {
        let oldRegion = try storedBeaconRegion(entityId: "replaced_inside")
        collector.locationManager(locationManager, didDetermineState: .inside, for: oldRegion)
        scheduler.advance(by: 20)
        var zone = try XCTUnwrap(AppZone.zone(identifier: oldRegion.identifier))
        zone.beaconUUID = UUID().uuidString
        try database.write { try zone.save($0) }
        let newRegion = try XCTUnwrap(zone.beaconRegion)
        collector.locationManager(locationManager, didDetermineState: .inside, for: newRegion)
        scheduler.advance(by: 5)
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [oldRegion.beaconIdentityConstraint])
        scheduler.advance(by: 19)
        XCTAssertEqual(locationManager.stoppedRangingConstraints.count, 1)
        scheduler.advance(by: 1)
        XCTAssertEqual(locationManager.startedRangingConstraints, [
            oldRegion.beaconIdentityConstraint, newRegion.beaconIdentityConstraint,
        ])
        XCTAssertEqual(locationManager.stoppedRangingConstraints, [
            oldRegion.beaconIdentityConstraint, newRegion.beaconIdentityConstraint,
        ])
        XCTAssertEqual(backgroundExecution.endCount, 1)
        XCTAssertTrue(delegate.events.isEmpty)
    }

    func testIgnoredRegions() {
        let region1 = CLCircularRegion(center: .init(latitude: 1, longitude: 2), radius: 30, identifier: "1")
        let region2 = CLCircularRegion(center: .init(latitude: 2, longitude: 1), radius: 30, identifier: "2")
        collector.ignoreNextState(for: region1)
        collector.locationManager(locationManager, didDetermineState: .inside, for: region1)
        collector.locationManager(locationManager, didDetermineState: .inside, for: region2)
        XCTAssertEqual(delegate.events, [.init(eventType: .region(region2, .inside), associatedZone: nil)])
        collector.locationManager(locationManager, didDetermineState: .outside, for: region1)
        XCTAssertEqual(delegate.events, [
            .init(eventType: .region(region2, .inside), associatedZone: nil),
            .init(eventType: .region(region1, .outside), associatedZone: nil),
        ])
    }
}

private class FakeZoneManagerCollectorDelegate: ZoneManagerCollectorDelegate {
    var states = [ZoneManagerState]()
    var events = [ZoneManagerEvent]()
    var onDidLog: ((ZoneManagerState) -> Void)?
    var onDidCollect: ((ZoneManagerEvent) -> Void)?

    func collector(_ collector: ZoneManagerCollector, didLog state: ZoneManagerState) {
        states.append(state)
        onDidLog?(state)
    }

    func collector(_ collector: ZoneManagerCollector, didCollect event: ZoneManagerEvent) {
        events.append(event)
        onDidCollect?(event)
    }
}
