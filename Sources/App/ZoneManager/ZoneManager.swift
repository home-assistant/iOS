import CoreLocation
import Foundation
import GRDB
import PromiseKit
import Shared
import UIKit

class ZoneManager {
    private struct FiredBeaconEntry {
        let constraint: CLBeaconIdentityConstraint
        let sendToken: UUID
        var requestPending: Bool
        var retryEvent: ZoneManagerEvent?
    }

    private struct BeaconEntryRetry {
        let constraint: CLBeaconIdentityConstraint
        let generation: UUID
    }

    private struct BeaconEntryGeneration {
        let constraint: CLBeaconIdentityConstraint
        let token: UUID
    }

    let locationManager: CLLocationManager
    let collector: ZoneManagerCollector
    let processor: ZoneManagerProcessor
    let regionFilter: ZoneManagerRegionFilter
    private(set) var zones: [AppZone]

    private var synchronizedRegions = Set<CLRegion>()
    private var firedBeaconEntries = [String: FiredBeaconEntry]()
    private var beaconEntryGenerations = [String: BeaconEntryGeneration]()
    private var beaconEntriesRetriedAfterIgnoredEvent = [String: BeaconEntryRetry]()
    private var observationToken: AnyDatabaseCancellable?
    private let isApplicationActive: () -> Bool
    private let syncExecutor: (@escaping () -> Void) -> Void

    private static let regionSyncQueue = DispatchQueue(label: "zone-manager-region-sync", qos: .utility)

    init(
        locationManager: CLLocationManager = .init(),
        collector: ZoneManagerCollector = ZoneManagerCollectorImpl(),
        processor: ZoneManagerProcessor = ZoneManagerProcessorImpl(),
        regionFilter: ZoneManagerRegionFilter = ZoneManagerRegionFilterImpl(),
        isApplicationActive: @escaping () -> Bool = { UIApplication.shared.applicationState == .active },
        syncExecutor: @escaping (@escaping () -> Void) -> Void = { work in
            ZoneManager.regionSyncQueue.async(execute: work)
        }
    ) {
        self.locationManager = locationManager
        self.collector = collector
        self.collector.isApplicationActive = isApplicationActive
        self.processor = processor
        self.regionFilter = regionFilter
        self.isApplicationActive = isApplicationActive
        self.syncExecutor = syncExecutor
        self.zones = AppZone.trackedZones()

        self.collector.delegate = self
        self.processor.delegate = self

        log(state: .initialize)

        updateLocationManager(isInitial: true)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(locationSettingDidChange),
            name: SettingsStore.locationRelatedSettingDidChange,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationWillResignActive),
            name: UIApplication.willResignActiveNotification,
            object: nil
        )
    }

    deinit {
        observationToken?.cancel()
        NotificationCenter.default.removeObserver(self)
        Current.Log.info("going away")
    }

    @objc private func locationSettingDidChange() {
        updateLocationManager(isInitial: false)
    }

    @objc func applicationDidBecomeActive() {
        guard Current.settingsStore.locationSources.zone else {
            collector.stopBackgroundBeaconMonitoring(manager: locationManager)
            return
        }

        collector.startForegroundBeaconScanning(
            in: synchronizedRegions,
            zones: zones,
            manager: locationManager
        )
        collector.stopBackgroundBeaconMonitoring(manager: locationManager)
    }

    @objc func applicationWillResignActive() {
        guard Current.settingsStore.locationSources.zone else {
            collector.stopForegroundBeaconScanning(manager: locationManager)
            return
        }
        collector.startBackgroundBeaconMonitoring(
            in: synchronizedRegions,
            manager: locationManager
        )
        collector.stopForegroundBeaconScanning(manager: locationManager)
    }

    private func updateLocationManager(isInitial: Bool) {
        with(locationManager) {
            $0.delegate = collector
            $0.allowsBackgroundLocationUpdates = true
            $0.pausesLocationUpdatesAutomatically = false

            if Current.settingsStore.locationSources.significantLocationChange {
                Current.Log.info("started monitoring siglog changes")
                $0.startMonitoringSignificantLocationChanges()
            } else {
                Current.Log.info("not monitoring siglog changes")
                $0.stopMonitoringSignificantLocationChanges()
            }
        }

        if isInitial {
            let observation = ValueObservation.tracking { db in
                try AppZone
                    .filter(Column(DatabaseTables.AppZone.trackingEnabled.rawValue) == true)
                    .fetchAll(db)
            }
            // .immediate delivers the initial zones synchronously (we are on the
            // main queue), matching the previous Realm behavior of monitoring
            // regions as soon as the manager is created.
            observationToken = observation.start(
                in: Current.database(),
                scheduling: .immediate,
                onError: { error in
                    Current.Log.error("couldn't sync zones: \(error)")
                },
                onChange: { [weak self] zones in
                    guard let self else { return }
                    self.zones = zones
                    sync(zones: AnyCollection(zones))
                }
            )
        } else {
            sync(zones: AnyCollection(zones))
        }
    }

    private func log(state: ZoneManagerState) {
        Current.Log.info(state)
    }

    private func perform(event: ZoneManagerEvent) {
        // although technically the processor also does this, it does it after some async processing.
        // let's be very confident that we're not going to miss out on an update due to being suspended,
        // so the background task starts before any asynchronous work (like fetching the current SSID).
        let performPromise = Current.backgroundTask(withName: BackgroundTask.zoneManagerPerformEvent.rawValue) { _ in
            processor.perform(event: event)
        }.get { [weak self] _ in
            // a location change means we should consider changing our monitored regions
            // ^ not tap for this side effect because we don't want to do this on failure
            guard let self else { return }
            sync(zones: AnyCollection(zones))
        }

        Guarantee<String?> { seal in
            Task {
                await seal(Current.connectivity.currentWiFiSSID())
            }
        }.done { currentSSID in
            let logPayload: [String: String] = [
                "start_ssid": currentSSID ?? "none",
                "event": event.description,
            ]

            performPromise.done {
                Current.clientEventStore.addEvent(ClientEvent(
                    text: "Updated location",
                    type: .locationUpdate,
                    payload: logPayload
                ))
            }.catch { error in
                Current.Log.error("ZoneManagerPerformEvent background task error for \(event): \(error)")

                var updatedPayload = logPayload
                updatedPayload["error"] = String(describing: error)

                Current.clientEventStore.addEvent(ClientEvent(
                    text: "Didn't update: \(error.localizedDescription)",
                    type: .locationUpdate,
                    payload: updatedPayload
                ))

                Current.notificationDispatcher.send(.init(
                    id: .debug,
                    title: "DEBUG: Failed to perform ZoneManager event",
                    body: "Event: \(event.eventType.description), error: \(error.localizedDescription)"
                ))
            }
        }
    }

    private func fire(event: ZoneManagerEvent) {
        guard let zone = event.associatedZone,
              let server = Current.servers.server(forServerIdentifier: zone.serverIdentifier) else { return }

        switch event.eventType {
        case let .region(region, state):
            if let beaconRegion = region as? CLBeaconRegion {
                if state == .inside,
                   let retry = beaconEntriesRetriedAfterIgnoredEvent[beaconRegion.identifier],
                   retry.constraint == beaconRegion.beaconIdentityConstraint,
                   retry.generation == event.beaconEntryGeneration {
                    if var fired = firedBeaconEntries[beaconRegion.identifier],
                       fired.constraint == retry.constraint,
                       fired.requestPending {
                        fired.retryEvent = event
                        firedBeaconEntries[beaconRegion.identifier] = fired
                    } else {
                        beaconEntriesRetriedAfterIgnoredEvent.removeValue(forKey: beaconRegion.identifier)
                    }
                    return
                }
                if state == .outside,
                   firedBeaconEntries[beaconRegion.identifier]?.constraint == beaconRegion.beaconIdentityConstraint {
                    firedBeaconEntries.removeValue(forKey: beaconRegion.identifier)
                    beaconEntriesRetriedAfterIgnoredEvent.removeValue(forKey: beaconRegion.identifier)
                }
            }
            guard let api = Current.api(for: server) else {
                Current.Log.error("No API available to fire ZoneManager event, server: \(server)")
                return
            }
            let beaconEntrySendToken: UUID?
            if Current.isTestFlight, let beaconRegion = region as? CLBeaconRegion, state == .inside {
                let sendToken = UUID()
                firedBeaconEntries[beaconRegion.identifier] = FiredBeaconEntry(
                    constraint: beaconRegion.beaconIdentityConstraint,
                    sendToken: sendToken,
                    requestPending: true,
                    retryEvent: nil
                )
                beaconEntrySendToken = sendToken
            } else {
                beaconEntrySendToken = nil
            }
            let eventInfo = api.zoneStateEvent(region: region, state: state, zone: zone)
            api.CreateEvent(eventType: eventInfo.eventType, eventData: eventInfo.eventData).pipe { [weak self] result in
                switch result {
                case .fulfilled:
                    Current.Log.info("Fired ZoneManager event")
                    if let beaconRegion = region as? CLBeaconRegion,
                       let sendToken = beaconEntrySendToken {
                        self?.finishBeaconEntryRequest(result, for: beaconRegion, sendToken: sendToken)
                    }
                case let .rejected(error):
                    if let beaconRegion = region as? CLBeaconRegion,
                       let sendToken = beaconEntrySendToken {
                        self?.finishBeaconEntryRequest(result, for: beaconRegion, sendToken: sendToken)
                    }
                    let message = "Failed to fire ZoneManager event: \(error.localizedDescription)"
                    Current.Log.error(message)
                    Current.clientEventStore.addEvent(.init(text: message, type: .locationUpdate))
                    Current.notificationDispatcher.send(.init(
                        id: .debug,
                        title: "DEBUG: Failed to fire ZoneManager",
                        body: message
                    ))
                }
            }
        case .locationChange:
            break
        }
    }

    private func finishBeaconEntryRequest(
        _ result: Result<Void>,
        for region: CLBeaconRegion,
        sendToken: UUID
    ) {
        let identifier = region.identifier
        guard var fired = firedBeaconEntries[identifier], fired.sendToken == sendToken else { return }

        let retryEvent = fired.retryEvent
        switch result {
        case .fulfilled:
            fired.requestPending = false
            fired.retryEvent = nil
            firedBeaconEntries[identifier] = fired
        case .rejected:
            firedBeaconEntries.removeValue(forKey: identifier)
        }

        guard let retryEvent else {
            if case .rejected = result {
                beaconEntriesRetriedAfterIgnoredEvent.removeValue(forKey: identifier)
            }
            return
        }

        let generation = retryEvent.beaconEntryGeneration
        guard beaconEntryGenerations[identifier]?.token == generation,
              beaconEntriesRetriedAfterIgnoredEvent[identifier]?.generation == generation else {
            if case .rejected = result {
                beaconEntriesRetriedAfterIgnoredEvent.removeValue(forKey: identifier)
            }
            return
        }

        beaconEntriesRetriedAfterIgnoredEvent.removeValue(forKey: identifier)
        fire(event: retryEvent)
    }

    private func sync(zones: AnyCollection<AppZone>) {
        syncExecutor { [weak self] in
            self?.syncNow(zones: zones)
        }
    }

    /// Runs on the sync executor: `monitoredRegions` and `location` perform synchronous XPC to
    /// locationd, which hangs the main thread when the daemon is slow to reply (this was the app's
    /// top field hang), so they must be read off the main thread.
    private func syncNow(zones: AnyCollection<AppZone>) {
        let currentRegions = locationManager.monitoredRegions
        let desiredRegions = regionFilter.regions(
            from: zones,
            currentRegions: AnyCollection(currentRegions),
            lastLocation: locationManager.location
        )

        let actual = Set(currentRegions.map(ZoneManagerEquatableRegion.init(region:)))
        let expected: Set<ZoneManagerEquatableRegion>

        if Current.settingsStore.locationSources.zone {
            expected = Set(desiredRegions.map(ZoneManagerEquatableRegion.init(region:)))
        } else {
            expected = Set()
        }

        let needsRemoval = actual.subtracting(expected)
        let needsAddition = expected.subtracting(actual)

        let trackedZones = Array(zones)

        // Applied on the main thread because the collector (and its ignore-next-state bookkeeping)
        // is only ever touched from there; synchronously, so the next queued sync's reads observe
        // these mutations and can't re-add the same regions.
        Self.runOnMain { [self] in
            let expectedRegions = Set(expected.map(\.region))
            // Reconciliation is not a lifecycle wake: an unchanged definition must not
            // re-arm a completed bounded scan after every successful location event.
            let previousBeacons = Set(
                synchronizedRegions.filter { $0 is CLBeaconRegion }
                    .map(ZoneManagerEquatableRegion.init(region:))
            )
            let expectedBeacons = Set(
                expectedRegions.filter { $0 is CLBeaconRegion }
                    .map(ZoneManagerEquatableRegion.init(region:))
            )
            let beaconDefinitionsChanged = previousBeacons != expectedBeacons
            synchronizedRegions = expectedRegions
            // process removals before additions
            // this is important because the system is focused on identifier
            for region in needsRemoval.map(\.region) {
                Current.clientEventStore.addEvent(ClientEvent(
                    text: "Ending monitoring \(region.identifier)",
                    type: .locationUpdate,
                    payload: [
                        "region": String(describing: region),
                    ]
                ))
                locationManager.stopMonitoring(for: region)
            }

            for region in needsAddition.map(\.region) {
                Current.clientEventStore.addEvent(ClientEvent(
                    text: "Initially monitoring \(region.identifier)",
                    type: .locationUpdate,
                    payload: [
                        "region": String(describing: region),
                    ]
                ))

                collector.ignoreNextState(for: region)
                processor.resetExitReporting(for: region)
                locationManager.startMonitoring(for: region)
            }

            if isApplicationActive() {
                collector.startForegroundBeaconScanning(
                    in: expectedRegions,
                    zones: trackedZones,
                    manager: locationManager
                )
                collector.stopBackgroundBeaconMonitoring(manager: locationManager)
            } else {
                if beaconDefinitionsChanged {
                    collector.startBackgroundBeaconMonitoring(in: expectedRegions, manager: locationManager)
                }
                collector.stopForegroundBeaconScanning(manager: locationManager)
            }
        }

        let counts = (
            beacon: expected.filter { $0.region is CLBeaconRegion }.count,
            circular: expected.filter { $0.region is CLCircularRegion }.count,
            zone: Set(zones).count
        )

        Current.Log.info {
            let info = [
                "available \(zones.count)",
                "enabled \(Current.settingsStore.locationSources.zone)",
                "monitoring \(expected.count) (\(counts))",
                "started \(needsAddition.count)",
                "ended \(needsRemoval.count)",
            ]
            return info.joined(separator: ", ")
        }
    }

    private static func runOnMain(_ work: () -> Void) {
        if Thread.isMainThread {
            work()
        } else {
            DispatchQueue.main.sync(execute: work)
        }
    }
}

extension ZoneManager: ZoneManagerCollectorDelegate {
    func collector(_ collector: ZoneManagerCollector, didLog state: ZoneManagerState) {
        log(state: state)
    }

    func collector(_ collector: ZoneManagerCollector, didCollect originalEvent: ZoneManagerEvent) {
        var event = originalEvent
        if Current.isTestFlight, case let .region(region as CLBeaconRegion, state) = event.eventType {
            switch state {
            case .inside:
                let generation: BeaconEntryGeneration
                if let current = beaconEntryGenerations[region.identifier],
                   current.constraint == region.beaconIdentityConstraint {
                    generation = current
                } else {
                    generation = BeaconEntryGeneration(constraint: region.beaconIdentityConstraint, token: UUID())
                    beaconEntryGenerations[region.identifier] = generation
                }
                event.beaconEntryGeneration = generation.token
            case .outside:
                if beaconEntryGenerations[region.identifier]?.constraint == region.beaconIdentityConstraint {
                    beaconEntryGenerations.removeValue(forKey: region.identifier)
                }
            case .unknown:
                break
            }
        }
        fire(event: event)
        perform(event: event)
    }
}

extension ZoneManager: ZoneManagerProcessorDelegate {
    func processor(_ processor: ZoneManagerProcessor, didLog state: ZoneManagerState) {
        if Current.isTestFlight,
           case let .didIgnore(event, error) = state,
           let reason = error as? ZoneManagerIgnoreReason,
           reason == .duringOneShot || isIgnoredSSID(reason),
           case let .region(region as CLBeaconRegion, .inside) = event.eventType {
            if let generation = event.beaconEntryGeneration,
               beaconEntryGenerations[region.identifier]?.constraint == region.beaconIdentityConstraint,
               beaconEntryGenerations[region.identifier]?.token == generation,
               firedBeaconEntries[region.identifier]?.constraint == region.beaconIdentityConstraint {
                beaconEntriesRetriedAfterIgnoredEvent[region.identifier] = BeaconEntryRetry(
                    constraint: region.beaconIdentityConstraint,
                    generation: generation
                )
                collector.rearmBeaconEntryAfterIgnoredEvent(event, reason: reason)
            }
        }
        log(state: state)
    }

    private func isIgnoredSSID(_ reason: ZoneManagerIgnoreReason) -> Bool {
        if case .ignoredSSID = reason { return true }
        return false
    }
}
