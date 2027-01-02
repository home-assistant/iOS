import CoreLocation
import Foundation
import GRDB
import PromiseKit
import Shared
#if os(macOS)
import AppKit
#else
import UIKit
#endif

class ZoneManager {
    let locationManager: CLLocationManager
    let collector: ZoneManagerCollector
    let processor: ZoneManagerProcessor
    let regionFilter: ZoneManagerRegionFilter
    private(set) var zones: [AppZone]

    private var observationToken: AnyDatabaseCancellable?
    private let syncExecutor: (@escaping () -> Void) -> Void

    private static let regionSyncQueue = DispatchQueue(label: "zone-manager-region-sync", qos: .utility)

    #if os(macOS)
    /// A Mac asks for the location permission as soon as anything listens for the location, where iOS waits
    /// for a request. So nothing is monitored here until that question has been answered elsewhere.
    private var isWaitingForPermission = false
    #endif

    init(
        locationManager: CLLocationManager = .init(),
        collector: ZoneManagerCollector = ZoneManagerCollectorImpl(),
        processor: ZoneManagerProcessor = ZoneManagerProcessorImpl(),
        regionFilter: ZoneManagerRegionFilter = ZoneManagerRegionFilterImpl(),
        syncExecutor: @escaping (@escaping () -> Void) -> Void = { work in
            ZoneManager.regionSyncQueue.async(execute: work)
        }
    ) {
        self.locationManager = locationManager
        self.collector = collector
        self.processor = processor
        self.regionFilter = regionFilter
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
    }

    deinit {
        observationToken?.cancel()
        Current.Log.info("going away")
    }

    @objc private func locationSettingDidChange() {
        updateLocationManager(isInitial: false)
    }

    private func updateLocationManager(isInitial: Bool) {
        with(locationManager) {
            $0.delegate = collector
            // A Mac app is never suspended, and Core Location raises an exception when an app without
            // a location background mode asks for background updates there.
            #if !os(macOS)
            $0.allowsBackgroundLocationUpdates = true
            #endif
            $0.pausesLocationUpdatesAutomatically = false

            #if os(macOS)
            isWaitingForPermission = $0.authorizationStatus == .notDetermined
            guard !isWaitingForPermission else {
                Current.Log.info("not monitoring the location before its permission is decided")
                return
            }
            #endif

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
            guard let api = Current.api(for: server) else {
                Current.Log.error("No API available to fire ZoneManager event, server: \(server)")
                return
            }
            let eventInfo = api.zoneStateEvent(region: region, state: state, zone: zone)
            api.CreateEvent(eventType: eventInfo.eventType, eventData: eventInfo.eventData).pipe { result in
                switch result {
                case .fulfilled:
                    Current.Log.info("Fired ZoneManager event")
                case let .rejected(error):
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

    private func sync(zones: AnyCollection<AppZone>) {
        syncExecutor { [weak self] in
            self?.syncNow(zones: zones)
        }
    }

    /// Runs on the sync executor: `monitoredRegions` and `location` perform synchronous XPC to
    /// locationd, which hangs the main thread when the daemon is slow to reply (this was the app's
    /// top field hang), so they must be read off the main thread.
    private func syncNow(zones: AnyCollection<AppZone>) {
        #if os(macOS)
        guard locationManager.authorizationStatus != .notDetermined else { return }
        #endif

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

        // Applied on the main thread because the collector (and its ignore-next-state bookkeeping)
        // is only ever touched from there; synchronously, so the next queued sync's reads observe
        // these mutations and can't re-add the same regions.
        Self.runOnMain { [self] in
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

    func collector(_ collector: ZoneManagerCollector, didCollect event: ZoneManagerEvent) {
        fire(event: event)
        perform(event: event)
    }

    #if os(macOS)
    func collectorDidChangeAuthorization(_ collector: ZoneManagerCollector) {
        guard isWaitingForPermission, locationManager.authorizationStatus != .notDetermined else { return }
        updateLocationManager(isInitial: false)
    }
    #endif
}

extension ZoneManager: ZoneManagerProcessorDelegate {
    func processor(_ processor: ZoneManagerProcessor, didLog state: ZoneManagerState) {
        log(state: state)
    }
}
