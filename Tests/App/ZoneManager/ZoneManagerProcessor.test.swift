import CoreLocation
import Foundation
import GRDB
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import XCTest

class ZoneManagerProcessorTests: XCTestCase {
    /// Puts back the fake servers and other `Current` members this class swaps in, which would
    /// otherwise receive sensor updates for the rest of the run.
    private var currentSnapshot: CurrentSnapshot!

    private var apis: [FakeHassAPI]!
    private var (oneShotLocationPromise, oneShotLocationSeal) = Promise<CLLocation>.pending()
    private var (submitLocationPromise, submitLocationSeal) = Promise<Void>.pending()
    private var delegate: FakeZoneManagerProcessorDelegate!
    private var processor: ZoneManagerProcessorImpl!

    private var database: DatabaseQueue!
    private var previousDatabase: (() -> DatabaseQueue)!
    private var circularRegion: CLCircularRegion!
    private var circularRegionZone: AppZone?
    private var beaconRegion: CLBeaconRegion!
    private var beaconRegionZone: AppZone?

    override func setUpWithError() throws {
        try super.setUpWithError()
        currentSnapshot = CurrentSnapshot()

        Current.connectivity.currentNetworkState = { NetworkState(ssid: "wifi_name") }

        database = try DatabaseQueue()
        try AppZoneTable().createIfNeeded(database: database)
        previousDatabase = Current.database
        Current.database = { self.database }

        circularRegion = CLCircularRegion(
            center: .init(latitude: 9.54, longitude: 3.05),
            radius: 44,
            identifier: "circular_region"
        )

        beaconRegion = CLBeaconRegion(
            uuid: UUID(),
            identifier: "beacon_region"
        )

        let servers = FakeServerManager(initial: 2)
        let server1 = servers.all[0]
        let server2 = servers.all[1]
        apis = servers.all.map {
            with(FakeHassAPI(server: $0)) {
                let (newPromise, newSeal) = Promise<Void>.pending()
                submitLocationPromise.pipe(to: newSeal.resolve)
                $0.submitLocationPromise = newPromise
            }
        }
        Current.servers = servers
        Current.cachedApis = [server1.identifier: apis[0], server2.identifier: apis[1]]

        Current.location.oneShotLocation = { _, _ in self.oneShotLocationPromise }
        delegate = FakeZoneManagerProcessorDelegate()
        processor = ZoneManagerProcessorImpl()
        processor.delegate = delegate
    }

    override func tearDown() {
        Current.database = previousDatabase
        Current.settingsStore.regionEnterMaximumFuzzDistance = SettingsStore.defaultRegionEnterMaximumFuzzDistance

        currentSnapshot.restore()
        // XCTest keeps every test case instance for the whole run, so what the properties hold
        // would outlive the test: each API stays registered with the app's sensor container.
        processor = nil
        delegate = nil
        apis = nil
        super.tearDown()
    }

    func setUpZones(
        circular: (CLCircularRegion, inout AppZone) throws -> Void = { _, _ in },
        beacon: (CLBeaconRegion, inout AppZone) throws -> Void = { _, _ in }
    ) throws {
        var circularZone = AppZone(entityId: "circular_region", serverIdentifier: "")
        circularZone.identifier = circularRegion.identifier
        circularZone.radius = circularRegion.radius
        circularZone.latitude = circularRegion.center.latitude
        circularZone.longitude = circularRegion.center.longitude
        try circular(circularRegion, &circularZone)
        circularRegionZone = circularZone

        var beaconZone = AppZone(entityId: "beacon_region", serverIdentifier: "")
        beaconZone.identifier = beaconRegion.identifier
        beaconZone.beaconUUID = beaconRegion.uuid.uuidString
        try beacon(beaconRegion, &beaconZone)
        beaconRegionZone = beaconZone

        try database.write { db in
            try circularZone.save(db)
            try beaconZone.save(db)
        }
    }

    func testNoAPIFails() throws {
        Current.servers.removeAll()
        let now = Date()
        Current.date = { now }

        let locations = [
            CLLocation(
                coordinate: .init(latitude: 123, longitude: 1.23),
                altitude: 3.45,
                horizontalAccuracy: 1.25,
                verticalAccuracy: 0.36,
                timestamp: now.addingTimeInterval(-5.0)
            ),
        ]
        let promise = processor.perform(event: ZoneManagerEvent(eventType: .locationChange(locations)))

        // we don't care which this flow wants
        let oneShotLocation = CLLocation(latitude: 1, longitude: 1)
        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        XCTAssertNoThrow(try hang(promise))
    }

    func testPerformingOneShotErrors() throws {
        Current.isPerformingSingleShotLocationQuery = true
        let promise = processor.perform(event: ZoneManagerEvent(eventType: .locationChange([])))
        XCTAssertEqual(try hangForIgnoreReason(promise), .duringOneShot)
        Current.isPerformingSingleShotLocationQuery = false
    }

    func testPerformingEmptyLocations() throws {
        let promise = processor.perform(event: ZoneManagerEvent(eventType: .locationChange([])))

        XCTAssertEqual(try hangForIgnoreReason(promise), .locationMissingEntries)
    }

    func testLocationTooOld() throws {
        let wasCatalyst = Current.isCatalyst
        Current.isCatalyst = false

        let now = Date()
        Current.date = { now }

        let locations = [
            CLLocation(
                coordinate: .init(latitude: 123, longitude: 1.23),
                altitude: 3.45,
                horizontalAccuracy: 1.25,
                verticalAccuracy: 0.36,
                timestamp: now.addingTimeInterval(-201.0)
            ),
            CLLocation(
                coordinate: .init(latitude: 123, longitude: 1.23),
                altitude: 3.45,
                horizontalAccuracy: 1.25,
                verticalAccuracy: 0.36,
                timestamp: now.addingTimeInterval(-181.0)
            ),
        ]
        let promise = processor.perform(event: ZoneManagerEvent(eventType: .locationChange(locations)))

        XCTAssertEqual(try hangForIgnoreReason(promise), .locationUpdateTooOld)

        Current.isCatalyst = wasCatalyst
    }

    func testLocationTooOldOnCatalyst() throws {
        let wasCatalyst = Current.isCatalyst
        Current.isCatalyst = true

        let now = Date()
        Current.date = { now }

        let locations = [
            CLLocation(
                coordinate: .init(latitude: 123, longitude: 1.23),
                altitude: 3.45,
                horizontalAccuracy: 1.25,
                verticalAccuracy: 0.36,
                timestamp: now.addingTimeInterval(-31.0)
            ),
        ]
        let event = ZoneManagerEvent(eventType: .locationChange(locations))
        let promise = processor.perform(event: event)

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        // we don't care which this flow wants
        let oneShotLocation = CLLocation(latitude: 1, longitude: 1)
        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event.asTrigger())
            XCTAssertEqual(api.submitLocationInvocation?.location, oneShotLocation)
            XCTAssertNil(api.submitLocationInvocation?.zone)
        }

        XCTAssertTrue(promise.isFulfilled)

        Current.isCatalyst = wasCatalyst
    }

    func testLocationNotTooOld() throws {
        let wasCatalyst = Current.isCatalyst
        Current.isCatalyst = false

        let now = Date()
        Current.date = { now }

        let locations = [
            CLLocation(
                coordinate: .init(latitude: 123, longitude: 1.23),
                altitude: 3.45,
                horizontalAccuracy: 1.25,
                verticalAccuracy: 0.36,
                timestamp: now.addingTimeInterval(-5.0)
            ),
        ]
        let event = ZoneManagerEvent(eventType: .locationChange(locations))
        let promise = processor.perform(event: event)

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        // we don't care which this flow wants
        let oneShotLocation = CLLocation(latitude: 1, longitude: 1)
        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event.asTrigger())
            XCTAssertEqual(api.submitLocationInvocation?.location, oneShotLocation)
            XCTAssertNil(api.submitLocationInvocation?.zone)
        }

        XCTAssertTrue(promise.isFulfilled)

        Current.isCatalyst = wasCatalyst
    }

    func testPerformingZoneStateBad() throws {
        let promise = processor.perform(event: ZoneManagerEvent(eventType: .region(circularRegion, .unknown)))

        XCTAssertEqual(try hangForIgnoreReason(promise), .unknownRegionState)
    }

    func testNoAssociatedZone() throws {
        let promise = processor.perform(event: ZoneManagerEvent(eventType: .region(circularRegion, .inside)))

        XCTAssertEqual(try hangForIgnoreReason(promise), .unknownRegion)
    }

    func testTrackingDisabled() throws {
        try setUpZones(circular: { _, zone in
            zone.trackingEnabled = false
        })
        let promise = processor
            .perform(event: ZoneManagerEvent(
                eventType: .region(circularRegion, .inside),
                associatedZone: circularRegionZone
            ))
        XCTAssertEqual(try hangForIgnoreReason(promise), .zoneDisabled)
    }

    func testSSIDFiltered() throws {
        try setUpZones(circular: { _, zone in
            zone.ssidFilter.append("wifi_name")
        })
        let promise = processor
            .perform(event: ZoneManagerEvent(
                eventType: .region(circularRegion, .inside),
                associatedZone: circularRegionZone
            ))
        XCTAssertEqual(try hangForIgnoreReason(promise), .ignoredSSID("wifi_name"))
    }

    func testZoneAlreadyIn() throws {
        // e.g. small zones getting multiple regions each with differing state

        try setUpZones(circular: { _, zone in
            zone.inRegion = true
        })
        let promise = processor
            .perform(event: ZoneManagerEvent(
                eventType: .region(circularRegion, .inside),
                associatedZone: circularRegionZone
            ))

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        // we don't care which this flow wants
        oneShotLocationSeal.fulfill(.init(latitude: 1, longitude: 1))
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        XCTAssertTrue(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? false)
        XCTAssertTrue(promise.isFulfilled)
    }

    func testZoneAlreadyOut() throws {
        // e.g. small zones getting multiple regions each with differing state

        try setUpZones(circular: { _, zone in
            zone.inRegion = false
        })
        let promise = processor
            .perform(event: ZoneManagerEvent(
                eventType: .region(circularRegion, .outside),
                associatedZone: circularRegionZone
            ))

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        oneShotLocationSeal.fulfill(.init(latitude: 1, longitude: 1))
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        XCTAssertFalse(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? true)
        XCTAssertTrue(promise.isFulfilled)
    }

    func testMultiRegionExitsReportOnlyTheFirst() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = true
        })
        let zone = try XCTUnwrap(circularRegionZone)
        let subregions = zone.circularRegionsForMonitoring
        XCTAssertEqual(subregions.count, 3)

        let promises = subregions.map {
            processor.perform(event: ZoneManagerEvent(eventType: .region($0, .outside), associatedZone: zone))
        }

        oneShotLocationSeal.fulfill(.init(latitude: 1, longitude: 1))
        submitLocationSeal.fulfill(())
        waitForAll(promises)

        XCTAssertTrue(promises[0].isFulfilled)
        XCTAssertEqual(promises[1].result?.ignoreReason, .zoneAlreadyExited)
        XCTAssertEqual(promises[2].result?.ignoreReason, .zoneAlreadyExited)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, .GPSRegionExit)
        }
    }

    func testMultiRegionExitIsReportedWhenStoredStateIsAlreadyOutside() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = false
        })
        let zone = try XCTUnwrap(circularRegionZone)
        let subregion = try XCTUnwrap(zone.circularRegionsForMonitoring.last)

        let promise = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregion, .outside),
            associatedZone: zone
        ))

        oneShotLocationSeal.fulfill(.init(latitude: 1, longitude: 1))
        submitLocationSeal.fulfill(())
        waitForAll([promise])

        XCTAssertTrue(promise.isFulfilled)
        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, .GPSRegionExit)
        }
    }

    func testMultiRegionExitQueuedBeforeReenteringIsIgnored() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = true
        })
        let zone = try XCTUnwrap(circularRegionZone)
        let subregions = zone.circularRegionsForMonitoring

        let firstExit = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[0], .outside),
            associatedZone: zone
        ))
        let secondExit = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[1], .outside),
            associatedZone: zone
        ))
        let reenter = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[0], .inside),
            associatedZone: zone
        ))
        let exitAfterReentering = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[0], .outside),
            associatedZone: zone
        ))

        oneShotLocationSeal.fulfill(.init(latitude: 1, longitude: 1))
        submitLocationSeal.fulfill(())
        waitForAll([firstExit, secondExit, reenter, exitAfterReentering])

        XCTAssertTrue(firstExit.isFulfilled)
        XCTAssertEqual(secondExit.result?.ignoreReason, .zoneAlreadyExited)
        XCTAssertTrue(reenter.isFulfilled)
        XCTAssertTrue(exitAfterReentering.isFulfilled)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, .GPSRegionExit)
        }
    }

    func testMultiRegionEnterIgnoredDuringOneShotStillAllowsTheNextExit() throws {
        try setUpZones()
        let zone = try XCTUnwrap(circularRegionZone)
        let subregions = zone.circularRegionsForMonitoring

        let firstExit = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[0], .outside),
            associatedZone: zone
        ))
        oneShotLocationSeal.fulfill(.init(latitude: 1, longitude: 1))
        submitLocationSeal.fulfill(())
        waitForAll([firstExit])
        XCTAssertTrue(firstExit.isFulfilled)

        Current.isPerformingSingleShotLocationQuery = true
        let reenter = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[0], .inside),
            associatedZone: zone
        ))
        waitForAll([reenter])
        Current.isPerformingSingleShotLocationQuery = false
        XCTAssertEqual(reenter.result?.ignoreReason, .duringOneShot)

        let nextExit = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[1], .outside),
            associatedZone: zone
        ))
        waitForAll([nextExit])
        XCTAssertTrue(nextExit.isFulfilled)
    }

    func testMultiRegionExitWithFixStillInsideZoneLetsTheNextRegionReport() throws {
        try setUpZones()
        let zone = try XCTUnwrap(circularRegionZone)
        let subregions = zone.circularRegionsForMonitoring

        let promises = subregions.prefix(2).map {
            processor.perform(event: ZoneManagerEvent(eventType: .region($0, .outside), associatedZone: zone))
        }

        oneShotLocationSeal.fulfill(CLLocation(
            coordinate: zone.center,
            altitude: 0,
            horizontalAccuracy: 20,
            verticalAccuracy: 0,
            timestamp: Date()
        ))
        submitLocationSeal.fulfill(())
        waitForAll(promises)

        XCTAssertTrue(promises[0].isFulfilled)
        XCTAssertTrue(promises[1].isFulfilled)
    }

    func testMultiRegionExitAfterDeduplicationIntervalIsReported() throws {
        try setUpZones()
        let zone = try XCTUnwrap(circularRegionZone)
        let subregions = zone.circularRegionsForMonitoring
        var now = Date()
        Current.date = { now }

        let firstExit = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[0], .outside),
            associatedZone: zone
        ))
        oneShotLocationSeal.fulfill(.init(latitude: 1, longitude: 1))
        submitLocationSeal.fulfill(())
        waitForAll([firstExit])
        XCTAssertTrue(firstExit.isFulfilled)

        now.addTimeInterval(ZoneManagerProcessorImpl.multiRegionExitDeduplicationInterval + 1)

        let laterExit = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[1], .outside),
            associatedZone: zone
        ))
        waitForAll([laterExit])
        XCTAssertTrue(laterExit.isFulfilled)
    }

    func testResettingExitReportingLetsTheNextRegionReport() throws {
        try setUpZones()
        let zone = try XCTUnwrap(circularRegionZone)
        let subregions = zone.circularRegionsForMonitoring

        let firstExit = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[0], .outside),
            associatedZone: zone
        ))
        oneShotLocationSeal.fulfill(.init(latitude: 1, longitude: 1))
        submitLocationSeal.fulfill(())
        waitForAll([firstExit])
        XCTAssertTrue(firstExit.isFulfilled)

        processor.resetExitReporting(for: subregions[0])

        let nextExit = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[1], .outside),
            associatedZone: zone
        ))
        waitForAll([nextExit])
        XCTAssertTrue(nextExit.isFulfilled)
    }

    func testMultiRegionExitThatFailsLetsTheNextRegionReport() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = true
        })
        let zone = try XCTUnwrap(circularRegionZone)
        let subregions = zone.circularRegionsForMonitoring

        enum FakeError: Error { case error }
        let failedExit = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[0], .outside),
            associatedZone: zone
        ))
        oneShotLocationSeal.reject(FakeError.error)
        waitForAll([failedExit])

        XCTAssertTrue(failedExit.isRejected)
        for api in apis {
            XCTAssertNil(api.submitLocationInvocation)
        }

        (oneShotLocationPromise, oneShotLocationSeal) = Promise<CLLocation>.pending()
        let nextExit = processor.perform(event: ZoneManagerEvent(
            eventType: .region(subregions[1], .outside),
            associatedZone: zone
        ))
        oneShotLocationSeal.fulfill(.init(latitude: 1, longitude: 1))
        submitLocationSeal.fulfill(())
        waitForAll([nextExit])

        XCTAssertTrue(nextExit.isFulfilled)
        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, .GPSRegionExit)
        }
    }

    func testZoneUpdatedToInside() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = false
        })
        let promise = processor
            .perform(event: ZoneManagerEvent(
                eventType: .region(circularRegion, .inside),
                associatedZone: circularRegionZone
            ))

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        oneShotLocationSeal.fulfill(.init(latitude: 1, longitude: 1))
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        XCTAssertTrue(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? false)
    }

    func testZoneUpdatedToOutside() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = true
        })
        let promise = processor
            .perform(event: ZoneManagerEvent(
                eventType: .region(circularRegion, .outside),
                associatedZone: circularRegionZone
            ))

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        oneShotLocationSeal.fulfill(.init(latitude: 1, longitude: 1))
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        XCTAssertFalse(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? true)
    }

    func testBeaconExitResetsRegionWithoutSubmittingIncompleteLocation() throws {
        try setUpZones(beacon: { _, zone in
            zone.inRegion = true
        })
        let event = ZoneManagerEvent(
            eventType: .region(beaconRegion, .outside),
            associatedZone: beaconRegionZone
        )
        let promise = processor.perform(event: event)

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        oneShotLocationSeal.fulfill(.init(latitude: 1, longitude: 1))
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? ZoneManagerIgnoreReason, .beaconExitIgnored)
        }
        XCTAssertFalse(AppZone.zone(identifier: beaconRegion.identifier)?.inRegion ?? true)
        for api in apis {
            XCTAssertNil(api.submitLocationInvocation)
        }
    }

    func testPassiveBeaconEnterIgnored() throws {
        try setUpZones(beacon: { _, zone in
            zone.inRegion = false
            zone.isPassive = true
        })
        let promise = processor
            .perform(event: ZoneManagerEvent(
                eventType: .region(beaconRegion, .inside),
                associatedZone: beaconRegionZone
            ))

        // if an update were submitted, let it finish so the test fails instead of hanging
        submitLocationSeal.fulfill(())

        XCTAssertEqual(try hangForIgnoreReason(promise), .passiveBeaconIgnored)

        // the zone center must not be sent as the device location
        for api in apis {
            XCTAssertNil(api.submitLocationInvocation)
        }

        // it should still update the zone
        XCTAssertTrue(AppZone.zone(identifier: beaconRegion.identifier)?.inRegion ?? false)
    }

    func testPendingBeaconEventDoesNotUpdateReplacementDefinition() throws {
        try setUpZones()
        let networkStateRequested = expectation(description: "wait for fresh SSID lookup")
        var networkStateContinuation: CheckedContinuation<NetworkState, Never>?
        Current.connectivity.currentNetworkState = {
            await withCheckedContinuation { continuation in
                networkStateContinuation = continuation
                networkStateRequested.fulfill()
            }
        }

        let event = ZoneManagerEvent(
            eventType: .region(beaconRegion, .inside),
            associatedZone: beaconRegionZone
        )
        let promise = processor.perform(event: event)
        wait(for: [networkStateRequested], timeout: 10)

        var replacement = try XCTUnwrap(AppZone.zone(identifier: beaconRegion.identifier))
        replacement.beaconUUID = UUID().uuidString
        try database.write { try replacement.save($0) }
        networkStateContinuation?.resume(returning: NetworkState())

        XCTAssertEqual(try hangForIgnoreReason(promise), .beaconDefinitionChanged)
        XCTAssertFalse(try XCTUnwrap(AppZone.zone(identifier: beaconRegion.identifier)).inRegion)
    }

    func testOneShot() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = true
        })
        let event = ZoneManagerEvent(
            eventType: .region(circularRegion, .outside),
            associatedZone: circularRegionZone
        )
        let promise = processor.perform(event: event)

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        let oneShotLocation = CLLocation(latitude: 3.33, longitude: 4.44)
        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        XCTAssertFalse(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? true)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event.asTrigger())
            XCTAssertEqual(api.submitLocationInvocation?.location, oneShotLocation)
            XCTAssertEqual(api.submitLocationInvocation?.zone, circularRegionZone)
        }

        if let state = delegate.states.first {
            switch state {
            case .didReceive(event):
                // pass
                break
            default:
                XCTFail("incorrect state was logged")
            }
        } else {
            XCTFail("no state but one was expected")
        }
    }

    func testRegionEnterProducesInsideLocation() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = false
        })
        let event = ZoneManagerEvent(
            eventType: .region(circularRegion, .inside),
            associatedZone: circularRegionZone
        )
        let promise = processor.perform(event: event)

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        let oneShotLocation = { () -> CLLocation in
            let coordinate = circularRegion.center.moving(
                distance: .init(value: circularRegion.radius - 1, unit: .meters),
                direction: .init(value: 80, unit: .degrees)
            )
            return CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        }()

        XCTAssertTrue(circularRegion.contains(oneShotLocation.coordinate))

        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        XCTAssertTrue(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? false)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event.asTrigger())
            XCTAssertEqual(api.submitLocationInvocation?.location, oneShotLocation)
            XCTAssertEqual(api.submitLocationInvocation?.zone, circularRegionZone)
        }

        if let state = delegate.states.first {
            switch state {
            case .didReceive(event):
                // pass
                break
            default:
                XCTFail("incorrect state was logged")
            }
        } else {
            XCTFail("no state but one was expected")
        }
    }

    func testRegionExitProducesOutsideLocation() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = true
        })
        let event = ZoneManagerEvent(
            eventType: .region(circularRegion, .outside),
            associatedZone: circularRegionZone
        )
        let promise = processor.perform(event: event)

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        let oneShotLocation = { () -> CLLocation in
            let coordinate = circularRegion.center.moving(
                distance: .init(value: circularRegion.radius + 10, unit: .meters),
                direction: .init(value: 80, unit: .degrees)
            )
            return CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        }()

        XCTAssertTrue(!circularRegion.contains(oneShotLocation.coordinate))

        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        XCTAssertFalse(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? true)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event.asTrigger())
            XCTAssertEqual(api.submitLocationInvocation?.location, oneShotLocation)
            XCTAssertEqual(api.submitLocationInvocation?.zone, circularRegionZone)
        }

        if let state = delegate.states.first {
            switch state {
            case .didReceive(event):
                // pass
                break
            default:
                XCTFail("incorrect state was logged")
            }
        } else {
            XCTFail("no state but one was expected")
        }
    }

    func testRegionEnterProducesOutsideLocation() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = false
        })
        let event = ZoneManagerEvent(
            eventType: .region(circularRegion, .inside),
            associatedZone: circularRegionZone
        )
        let promise = processor.perform(event: event)

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        let oneShotLocation = { () -> CLLocation in
            let coordinate = circularRegion.center.moving(
                distance: .init(value: circularRegion.radius + 10, unit: .meters),
                direction: .init(value: 80, unit: .degrees)
            )
            return CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        }()

        XCTAssertFalse(circularRegion.contains(oneShotLocation.coordinate))

        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        XCTAssertTrue(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? false)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event.asTrigger())

            // difference! this is the mutated one!
            if let sentLocation = api.submitLocationInvocation?.location {
                let regionWithAccuracy = CLCircularRegion(
                    center: circularRegion.center,
                    radius: circularRegion.radius + sentLocation.horizontalAccuracy,
                    identifier: ""
                )

                XCTAssertTrue(regionWithAccuracy.contains(sentLocation.coordinate))
                XCTAssertNotEqual(sentLocation.horizontalAccuracy, oneShotLocation.horizontalAccuracy)
            } else {
                XCTFail("didn't send a location")
            }

            XCTAssertEqual(api.submitLocationInvocation?.rawLocation, oneShotLocation)
            XCTAssertEqual(api.submitLocationInvocation?.zone, circularRegionZone)
        }

        if let state = delegate.states.first {
            switch state {
            case .didReceive(event):
                // pass
                break
            default:
                XCTFail("incorrect state was logged")
            }
        } else {
            XCTFail("no state but one was expected")
        }
    }

    func testRegionEnterFarOutsideLocationIsNotFuzzed() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = false
        })
        let event = ZoneManagerEvent(
            eventType: .region(circularRegion, .inside),
            associatedZone: circularRegionZone
        )
        let promise = processor.perform(event: event)

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        let oneShotLocation = { () -> CLLocation in
            let distance = circularRegion.radius + Current.settingsStore.regionEnterMaximumFuzzDistance + 500
            let coordinate = circularRegion.center.moving(
                distance: .init(value: distance, unit: .meters),
                direction: .init(value: 80, unit: .degrees)
            )
            return CLLocation(
                coordinate: coordinate,
                altitude: 0,
                horizontalAccuracy: 20,
                verticalAccuracy: 0,
                timestamp: Date()
            )
        }()

        XCTAssertFalse(circularRegion.contains(oneShotLocation.coordinate))

        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event.asTrigger())

            if let sentLocation = api.submitLocationInvocation?.location {
                XCTAssertEqual(sentLocation.coordinate.latitude, oneShotLocation.coordinate.latitude)
                XCTAssertEqual(sentLocation.coordinate.longitude, oneShotLocation.coordinate.longitude)
                XCTAssertEqual(sentLocation.horizontalAccuracy, oneShotLocation.horizontalAccuracy)

                let regionWithAccuracy = CLCircularRegion(
                    center: circularRegion.center,
                    radius: circularRegion.radius + sentLocation.horizontalAccuracy,
                    identifier: ""
                )

                XCTAssertFalse(regionWithAccuracy.contains(sentLocation.coordinate))
            } else {
                XCTFail("didn't send a location")
            }
        }
    }

    func testRegionEnterFarOutsideLocationIsFuzzedWithinRaisedLimit() throws {
        Current.settingsStore.regionEnterMaximumFuzzDistance = 2000
        XCTAssertEqual(Current.settingsStore.regionEnterMaximumFuzzDistance, 2000)

        try setUpZones(circular: { _, zone in
            zone.inRegion = false
        })
        let event = ZoneManagerEvent(
            eventType: .region(circularRegion, .inside),
            associatedZone: circularRegionZone
        )
        let promise = processor.perform(event: event)

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        let oneShotLocation = { () -> CLLocation in
            let distance = circularRegion.radius + SettingsStore.defaultRegionEnterMaximumFuzzDistance + 500
            let coordinate = circularRegion.center.moving(
                distance: .init(value: distance, unit: .meters),
                direction: .init(value: 80, unit: .degrees)
            )
            return CLLocation(
                coordinate: coordinate,
                altitude: 0,
                horizontalAccuracy: 20,
                verticalAccuracy: 0,
                timestamp: Date()
            )
        }()

        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        for api in apis {
            if let sentLocation = api.submitLocationInvocation?.location {
                XCTAssertGreaterThan(sentLocation.horizontalAccuracy, oneShotLocation.horizontalAccuracy)

                let regionWithAccuracy = CLCircularRegion(
                    center: circularRegion.center,
                    radius: circularRegion.radius + sentLocation.horizontalAccuracy,
                    identifier: ""
                )

                XCTAssertTrue(regionWithAccuracy.contains(sentLocation.coordinate))
            } else {
                XCTFail("didn't send a location")
            }
        }
    }

    func testRegionEnterProducesOutsideZone() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = false

            // we rely on the zone's values for this scenario's fuzzing
            XCTAssertTrue(circularRegion.radius > 0 && circularRegion.radius < 100)
            XCTAssertTrue(zone.radius > 0 && zone.radius < 100)
        })

        // grab the region that's the direction we're going in the one shot location below
        let eventRegion = try XCTUnwrap(
            circularRegionZone?.circularRegionsForMonitoring
                .first(where: { $0.identifier.contains("240") })
        )

        let event = ZoneManagerEvent(
            eventType: .region(eventRegion, .inside),
            associatedZone: circularRegionZone
        )
        let promise = processor.perform(event: event)

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        let distanceOut: CLLocationDistance = 14

        let oneShotLocation = try { () -> CLLocation in
            // moving toward one of the circle's centers guarantees we're pointed toward the intersection of all zones
            let coordinate = circularRegion.center.moving(
                distance: .init(value: circularRegion.radius + distanceOut, unit: .meters),
                direction: .init(value: 30, unit: .degrees)
            )
            let location = CLLocation(
                coordinate: coordinate,
                altitude: 0,
                horizontalAccuracy: distanceOut / 2.0 - 1,
                // less than distance to zone, big enough to overlap all 3 other zones
                verticalAccuracy: 0,
                timestamp: Date()
            )

            XCTAssertTrue(try XCTUnwrap(circularRegionZone?.circularRegionsForMonitoring.allSatisfy({ region in
                if region == eventRegion {
                    // we want to both fudge the accuracy for this region _and_ separately for the zone
                    return !region.containsWithAccuracy(location) &&
                        !circularRegion.containsWithAccuracy(
                            location.fuzzingAccuracy(
                                by: region.distanceWithAccuracy(from: location)
                            )
                        )
                } else {
                    // this test case is assuming the location touches _all_ the regions except for the one entering
                    return region.containsWithAccuracy(location)
                }
            })))

            // this test case is assuming this location does _not_ intersect the zone
            XCTAssertFalse(circularRegion.containsWithAccuracy(location))

            return location
        }()

        XCTAssertFalse(circularRegion.contains(oneShotLocation.coordinate))

        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        XCTAssertTrue(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? false)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event.asTrigger())

            if let sentLocation = api.submitLocationInvocation?.location {
                let regionWithAccuracy = CLCircularRegion(
                    center: circularRegion.center,
                    radius: circularRegion.radius + sentLocation.horizontalAccuracy,
                    identifier: ""
                )

                XCTAssertTrue(regionWithAccuracy.contains(sentLocation.coordinate))
            } else {
                XCTFail("didn't send a location")
            }

            XCTAssertEqual(api.submitLocationInvocation?.zone, circularRegionZone)
        }

        if let state = delegate.states.first {
            switch state {
            case .didReceive(event):
                // pass
                break
            default:
                XCTFail("incorrect state was logged")
            }
        } else {
            XCTFail("no state but one was expected")
        }
    }

    func testRegionEnterInsideAnotherZone() throws {
        var outerRegion: CLCircularRegion!
        var outerZone: AppZone!

        try setUpZones(circular: { region, zone in
            zone.inRegion = false

            outerZone = with(AppZone(entityId: "outer", serverIdentifier: "")) {
                $0.identifier = region.identifier + "-outer"
                $0.radius = region.radius * 2.0
                $0.latitude = region.center.latitude
                $0.longitude = region.center.longitude
            }
            outerRegion = outerZone.circularRegion
            try Current.database().write { db in
                try outerZone.save(db)
            }

            // we rely on the zone's values for this scenario's fuzzing
            XCTAssertTrue(circularRegion.radius > 0 && circularRegion.radius < 100)
            XCTAssertTrue(zone.radius > 0 && zone.radius < 100)
        })

        XCTAssertNotNil(outerZone)

        let event = ZoneManagerEvent(
            eventType: .region(circularRegion, .inside),
            associatedZone: circularRegionZone
        )
        let promise = processor.perform(event: event)

        let oneShotLocationCoordinate = circularRegion.center.moving(
            distance: .init(value: circularRegion.radius + 10, unit: .meters),
            direction: .init(value: 0, unit: .degrees)
        )
        let oneShotLocation = CLLocation(
            coordinate: oneShotLocationCoordinate,
            altitude: -1,
            horizontalAccuracy: 20,
            verticalAccuracy: 0,
            timestamp: Date()
        )

        XCTAssertFalse(circularRegion.contains(oneShotLocationCoordinate))
        XCTAssertTrue(outerRegion.contains(oneShotLocationCoordinate))

        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        let expectation = expectation(description: "promise")
        promise.ensure { expectation.fulfill() }.cauterize()

        wait(for: [expectation], timeout: 10.0)

        XCTAssertTrue(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? false)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event.asTrigger())

            if let sentLocation = api.submitLocationInvocation?.location {
                XCTAssertTrue(circularRegion.contains(sentLocation.coordinate))
                XCTAssertNotEqual(sentLocation.coordinate.toArray(), oneShotLocationCoordinate.toArray())
            } else {
                XCTFail("didn't send a location")
            }

            XCTAssertEqual(api.submitLocationInvocation?.zone, circularRegionZone)
        }

        if let state = delegate.states.first {
            switch state {
            case .didReceive(event):
                // pass
                break
            default:
                XCTFail("incorrect state was logged")
            }
        } else {
            XCTFail("no state but one was expected")
        }
    }

    func testRegionEnterOneSub100ButNotAllInsideAnotherZone() throws {
        // entering one region of a <100m zone, but not all, while still being inside another zone
        // this is making sure we don't fuzz coordinates when we don't believe we're inside the new zone

        var outerRegion: CLCircularRegion!
        var outerZone: AppZone!
        var smallRegion: CLCircularRegion!

        try setUpZones(circular: { region, zone in
            outerZone = try with(AppZone(entityId: "outer", serverIdentifier: "")) {
                $0.identifier = region.identifier + "-outer"
                $0.radius = region.radius * 2.0

                XCTAssert(zone.regionsForMonitoring.count > 1)
                smallRegion = try XCTUnwrap(zone.regionsForMonitoring.first as? CLCircularRegion)
                let offset = smallRegion.center.moving(
                    distance: .init(value: smallRegion.radius / 2.0, unit: .meters),
                    direction: .init(value: 0, unit: .degrees)
                )

                $0.latitude = offset.latitude
                $0.longitude = offset.longitude
            }
            outerRegion = outerZone.circularRegion
            try Current.database().write { db in
                try outerZone.save(db)
            }
        })

        XCTAssertNotNil(outerZone)

        let event = ZoneManagerEvent(
            eventType: .region(smallRegion, .inside),
            associatedZone: circularRegionZone
        )
        let promise = processor.perform(event: event)

        let oneShotLocationCoordinate = outerRegion.center

        // making sure we have the right test setup
        XCTAssertFalse(circularRegion.contains(oneShotLocationCoordinate))
        XCTAssertTrue(smallRegion.contains(oneShotLocationCoordinate))
        XCTAssertTrue(outerRegion.contains(oneShotLocationCoordinate))

        let oneShotLocation = CLLocation(
            coordinate: oneShotLocationCoordinate,
            altitude: -1,
            horizontalAccuracy: 20,
            verticalAccuracy: 0,
            timestamp: Date()
        )

        XCTAssertFalse(circularRegion.contains(oneShotLocationCoordinate))
        XCTAssertTrue(outerRegion.contains(oneShotLocationCoordinate))

        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        let expectation = expectation(description: "promise")
        promise.ensure { expectation.fulfill() }.cauterize()

        wait(for: [expectation], timeout: 10.0)

        XCTAssertTrue(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? false)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event.asTrigger())

            if let sentLocation = api.submitLocationInvocation?.location {
                XCTAssertEqual(sentLocation, oneShotLocation)
            } else {
                XCTFail("didn't send a location")
            }

            XCTAssertEqual(api.submitLocationInvocation?.zone, circularRegionZone)
        }

        if let state = delegate.states.first {
            switch state {
            case .didReceive(event):
                // pass
                break
            default:
                XCTFail("incorrect state was logged")
            }
        } else {
            XCTFail("no state but one was expected")
        }
    }

    func testNotOneShot() throws {
        try setUpZones(beacon: { _, zone in
            zone.inRegion = false
        })
        let event = ZoneManagerEvent(
            eventType: .region(beaconRegion, .inside),
            associatedZone: beaconRegionZone
        )
        let promise = processor.perform(event: event)

        let expectation = expectation(description: "promise")
        promise.ensure {
            expectation.fulfill()
        }.cauterize()

        submitLocationSeal.fulfill(())

        wait(for: [expectation], timeout: 10.0)

        XCTAssertFalse(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? true)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event.asTrigger())
            XCTAssertEqual(api.submitLocationInvocation?.location, event.associatedLocation)
            XCTAssertEqual(api.submitLocationInvocation?.zone, beaconRegionZone)
        }

        if let state = delegate.states.first {
            switch state {
            case .didReceive(event):
                // pass
                break
            default:
                XCTFail("incorrect state was logged")
            }
        } else {
            XCTFail("no state but one was expected")
        }
    }

    func testNotRecentlyUpdated() throws {
        let now = Date()
        Current.date = { now.addingTimeInterval(-60) }

        try setUpZones(circular: { _, zone in
            zone.inRegion = true
        })
        let event1 = ZoneManagerEvent(
            eventType: .region(circularRegion, .outside),
            associatedZone: circularRegionZone
        )
        let promise1 = processor.perform(event: event1)
        let event2 = ZoneManagerEvent(eventType: .locationChange([CLLocation(latitude: 1.22, longitude: 2.11)]))
        let promise2 = processor.perform(event: event2)

        let expectation1 = expectation(description: "promise1")
        let expectation2 = expectation(description: "promise2")
        promise1.ensure {
            expectation1.fulfill()
        }.cauterize()
        promise2.ensure {
            expectation2.fulfill()
        }.cauterize()

        let oneShotLocation = CLLocation(latitude: 3.33, longitude: 4.44)
        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        processor.onCompletedEvent = {
            Current.date = { now }
        }

        wait(for: [expectation1, expectation2], timeout: 10.0)

        XCTAssertFalse(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? true)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event2.asTrigger())
            XCTAssertEqual(api.submitLocationInvocation?.location, oneShotLocation)
            XCTAssertEqual(api.submitLocationInvocation?.zone, nil)
        }

        guard delegate.states.count == 2 else {
            XCTFail("should have had 2 states")
            return
        }

        let state1 = delegate.states[0]
        let state2 = delegate.states[1]

        switch state1 {
        case .didReceive(event1): break // pass
        default: XCTFail("incorrect type \(state1)")
        }

        switch state2 {
        case .didReceive(event2): break // pass
        default: XCTFail("incorrect type \(state2)")
        }
    }

    func testRecentlyUpdatedSuccessfullyThenLocation() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = true
        })
        let event1 = ZoneManagerEvent(
            eventType: .region(circularRegion, .outside),
            associatedZone: circularRegionZone
        )
        let promise1 = processor.perform(event: event1)
        let event2 = ZoneManagerEvent(eventType: .locationChange([CLLocation(latitude: 1.22, longitude: 2.11)]))
        let promise2 = processor.perform(event: event2)

        let expectation1 = expectation(description: "promise1")
        let expectation2 = expectation(description: "promise2")
        promise1.ensure {
            expectation1.fulfill()
        }.cauterize()
        promise2.ensure {
            expectation2.fulfill()
        }.cauterize()

        let oneShotLocation = CLLocation(latitude: 3.33, longitude: 4.44)
        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        wait(for: [expectation1, expectation2], timeout: 10.0)

        XCTAssertFalse(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? true)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event1.asTrigger())
            XCTAssertEqual(api.submitLocationInvocation?.location, oneShotLocation)
            XCTAssertEqual(api.submitLocationInvocation?.zone, circularRegionZone)
        }

        guard delegate.states.count == 2 else {
            XCTFail("should have had 2 states")
            return
        }

        let state1 = delegate.states[0]
        let state2 = delegate.states[1]

        switch state1 {
        case .didReceive(event1): break // pass
        default: XCTFail("incorrect type \(state1)")
        }

        switch state2 {
        case .didIgnore(event2, ZoneManagerIgnoreReason.recentlyUpdated): break // pass
        default: XCTFail("incorrect type \(state2)")
        }
    }

    func testRecentlyUpdatedSuccessfullyThenZone() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = true
        })
        let event1 = ZoneManagerEvent(
            eventType: .region(circularRegion, .outside),
            associatedZone: circularRegionZone
        )
        let promise1 = processor.perform(event: event1)
        let event2 = ZoneManagerEvent(
            eventType: .region(circularRegion, .outside),
            associatedZone: circularRegionZone
        )
        let promise2 = processor.perform(event: event2)

        let expectation1 = expectation(description: "promise1")
        let expectation2 = expectation(description: "promise2")
        promise1.ensure {
            expectation1.fulfill()
        }.cauterize()
        promise2.ensure {
            expectation2.fulfill()
        }.cauterize()

        let oneShotLocation = CLLocation(latitude: 3.33, longitude: 4.44)
        oneShotLocationSeal.fulfill(oneShotLocation)
        submitLocationSeal.fulfill(())

        wait(for: [expectation1, expectation2], timeout: 10.0)

        XCTAssertFalse(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? true)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event2.asTrigger())
            XCTAssertEqual(api.submitLocationInvocation?.location, oneShotLocation)
            XCTAssertEqual(api.submitLocationInvocation?.zone, circularRegionZone)
        }

        guard delegate.states.count == 2 else {
            XCTFail("should have had 2 states")
            return
        }

        let state1 = delegate.states[0]
        let state2 = delegate.states[1]

        switch state1 {
        case .didReceive(event1): break // pass
        default: XCTFail("incorrect type \(state1)")
        }

        switch state2 {
        case .didReceive(event2): break // pass
        default: XCTFail("incorrect type \(state2)")
        }
    }

    func testRecentlyUpdatedFailed() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = true
        })
        let event1 = ZoneManagerEvent(
            eventType: .region(circularRegion, .outside),
            associatedZone: circularRegionZone
        )
        let promise1 = processor.perform(event: event1)

        let oneShotLocation = CLLocation(latitude: 3.33, longitude: 4.44)
        oneShotLocationSeal.fulfill(oneShotLocation)
        enum FakeError: Error { case error }
        submitLocationSeal.reject(FakeError.error)

        (submitLocationPromise, submitLocationSeal) = Promise<Void>.pending()
        submitLocationSeal.fulfill(())

        for api in apis {
            XCTAssertNil(api.submitLocationInvocation)
        }

        let event2 = ZoneManagerEvent(eventType: .locationChange([CLLocation(latitude: 1.22, longitude: 2.11)]))
        let promise2 = processor.perform(event: event2)

        let expectation1 = expectation(description: "promise1")
        let expectation2 = expectation(description: "promise2")
        promise1.ensure {
            expectation1.fulfill()
        }.cauterize()
        promise2.ensure {
            expectation2.fulfill()
        }.cauterize()

        wait(for: [expectation1, expectation2], timeout: 10.0)

        XCTAssertFalse(AppZone.zone(identifier: circularRegion.identifier)?.inRegion ?? true)

        for api in apis {
            XCTAssertEqual(api.submitLocationInvocation?.updateType, event2.asTrigger())
            XCTAssertEqual(api.submitLocationInvocation?.location, oneShotLocation)
            XCTAssertEqual(api.submitLocationInvocation?.zone, nil)
        }

        guard delegate.states.count == 2 else {
            XCTFail("should have had 2 states")
            return
        }

        let state1 = delegate.states[0]
        let state2 = delegate.states[1]

        switch state1 {
        case .didReceive(event1): break // pass
        default: XCTFail("incorrect type \(state1)")
        }

        switch state2 {
        case .didReceive(event2): break // pass
        default: XCTFail("incorrect type \(state2)")
        }
    }

    func testConcurrentQueued() throws {
        try setUpZones(circular: { _, zone in
            zone.inRegion = true
        })
        let event1 = ZoneManagerEvent(
            eventType: .region(circularRegion, .outside),
            associatedZone: circularRegionZone
        )
        let promise1 = processor.perform(event: event1)
        let event2 = ZoneManagerEvent(
            eventType: .locationChange([.init(latitude: 1.22, longitude: 3.44)])
        )
        let promise2 = processor.perform(event: event2)

        var onCompletedEventCount = 0

        processor.onCompletedEvent = { [delegate] in
            onCompletedEventCount += 1
            XCTAssertEqual(delegate!.states.count, onCompletedEventCount)
        }

        let oneShotLocation = CLLocation(latitude: 3.33, longitude: 4.44)
        oneShotLocationSeal.fulfill(oneShotLocation)
        enum FakeError: Error { case error }
        submitLocationSeal.reject(FakeError.error)

        (submitLocationPromise, submitLocationSeal) = Promise<Void>.pending()
        submitLocationSeal.fulfill(())

        for api in apis {
            XCTAssertNil(api.submitLocationInvocation)
        }

        let expectation1 = expectation(description: "promise1")
        let expectation2 = expectation(description: "promise2")
        promise1.ensure {
            expectation1.fulfill()
        }.cauterize()
        promise2.ensure {
            expectation2.fulfill()
        }.cauterize()

        wait(for: [expectation1, expectation2], timeout: 10.0)
    }

    // MARK: -

    private func waitForAll(_ promises: [Promise<Void>]) {
        let expectation = expectation(description: "promises")
        when(resolved: promises).done { _ in expectation.fulfill() }
        wait(for: [expectation], timeout: 10.0)
    }

    private func hangForIgnoreReason(_ promise: Promise<Void>) throws -> ZoneManagerIgnoreReason {
        do {
            try hang(promise)
            XCTFail("expected error")
        } catch let error as ZoneManagerIgnoreReason {
            if let state = delegate.states.first {
                switch state {
                case let .didIgnore(_, innerError as ZoneManagerIgnoreReason):
                    XCTAssertEqual(innerError, error)
                default:
                    XCTFail("incorrect state was logged")
                }
            } else {
                XCTFail("delegate wasn't updated")
            }
            return error
        } catch {
            throw error
        }

        enum SomeError: Error {
            case blah
        }
        throw SomeError.blah
    }
}

private extension PromiseKit.Result where T == Void {
    var ignoreReason: ZoneManagerIgnoreReason? {
        switch self {
        case let .rejected(error as ZoneManagerIgnoreReason):
            return error
        default:
            return nil
        }
    }
}

class FakeZoneManagerProcessorDelegate: ZoneManagerProcessorDelegate {
    var states = [ZoneManagerState]()

    func processor(_ processor: ZoneManagerProcessor, didLog state: ZoneManagerState) {
        states.append(state)
    }
}

private class FakeHassAPI: HomeAssistantAPI {
    var submitLocationPromise: Promise<Void>?
    var submitLocationInvocation: (
        updateType: LocationUpdateTrigger,
        location: CLLocation?,
        rawLocation: CLLocation?,
        zone: AppZone?
    )?

    override func SubmitLocation(
        updateType: LocationUpdateTrigger,
        location: CLLocation?,
        rawLocation: CLLocation? = nil,
        zone: AppZone?
    ) -> Promise<Void> {
        submitLocationInvocation = (
            updateType: updateType,
            location: location,
            rawLocation: rawLocation,
            zone: zone
        )
        return submitLocationPromise!
    }
}
