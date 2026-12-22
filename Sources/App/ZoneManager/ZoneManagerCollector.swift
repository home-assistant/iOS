import CoreLocation
import Shared
import UIKit

protocol ZoneManagerCollectorDelegate: AnyObject {
    func collector(_ collector: ZoneManagerCollector, didLog state: ZoneManagerState)
    func collector(_ collector: ZoneManagerCollector, didCollect event: ZoneManagerEvent)
}

protocol ZoneManagerCollector: CLLocationManagerDelegate {
    var delegate: ZoneManagerCollectorDelegate? { get set }
    var isApplicationActive: () -> Bool { get set }
    func ignoreNextState(for region: CLRegion)
    func rearmBeaconEntryAfterIgnoredEvent(_ event: ZoneManagerEvent, reason: ZoneManagerIgnoreReason)
    func startForegroundBeaconScanning(in regions: Set<CLRegion>, manager: CLLocationManager)
    func startForegroundBeaconScanning(in regions: Set<CLRegion>, zones: [AppZone], manager: CLLocationManager)
    func stopForegroundBeaconScanning(manager: CLLocationManager)
    func startBackgroundBeaconMonitoring(in regions: Set<CLRegion>, manager: CLLocationManager)
    func stopBackgroundBeaconMonitoring(manager: CLLocationManager)
    func startOpportunisticBeaconScanning(in regions: Set<CLRegion>, manager: CLLocationManager)
}

extension ZoneManagerCollector {
    func startForegroundBeaconScanning(in regions: Set<CLRegion>, zones: [AppZone], manager: CLLocationManager) {
        startForegroundBeaconScanning(in: regions, manager: manager)
    }
}

class ZoneManagerCollectorImpl: NSObject, ZoneManagerCollector {
    private struct PendingBeaconEntry {
        let event: ZoneManagerEvent
        let constraint: CLBeaconIdentityConstraint
        let timeout: DispatchWorkItem
    }

    private struct ForegroundBeaconEntry {
        let event: ZoneManagerEvent
        let region: CLBeaconRegion
        let constraint: CLBeaconIdentityConstraint
    }

    private struct BeaconReconciliationState {
        var emptySampleCount = 0
        var firstEmptySampleAt: Date?
    }

    weak var delegate: ZoneManagerCollectorDelegate?

    private var ignoredNextRegions = Set<CLRegion>()
    private var pendingBeaconEntries = [String: PendingBeaconEntry]()
    private var foregroundBeaconEntries = [String: ForegroundBeaconEntry]()
    private var foregroundBeaconIdentifiersInside = [String: CLBeaconIdentityConstraint]()
    private var beaconEntriesAwaitingRetryAfterOneShot = [String: CLBeaconIdentityConstraint]()
    private var beaconEntriesBlockedBySSID = [String: CLBeaconIdentityConstraint]()
    private var observedBeaconExits = [String: CLBeaconIdentityConstraint]()
    private var opportunisticBeaconEntries = [String: ForegroundBeaconEntry]()
    private var backgroundBeaconRegions = [String: CLBeaconRegion]()
    private var beaconReconciliationStates = [String: BeaconReconciliationState]()
    private var beaconRangingRetryCounts = [CLBeaconIdentityConstraint: Int]()
    private var beaconRangingRetryWorkItems = [CLBeaconIdentityConstraint: DispatchWorkItem]()
    private var opportunisticBeaconScanTimeout: DispatchWorkItem?
    private var opportunisticScanRegions = [String: CLBeaconRegion]()
    private let beaconVerificationTimeout: TimeInterval
    private let opportunisticBeaconScanDuration: TimeInterval
    private let beaconExitReconciliationDuration: TimeInterval
    private let beaconExitMinimumEmptySamples: Int
    private let beaconRangingRetryLimit: Int
    private let beaconRangingRetryDelay: TimeInterval
    private let strongFarBeaconRSSIThreshold: Int
    private let now: () -> Date
    var isApplicationActive: () -> Bool
    private let schedule: (TimeInterval, DispatchWorkItem) -> Void
    private let backgroundExecution: BeaconScanBackgroundExecution

    init(
        beaconVerificationTimeout: TimeInterval = 25,
        opportunisticBeaconScanDuration: TimeInterval = 25,
        beaconExitReconciliationDuration: TimeInterval = 8,
        beaconExitMinimumEmptySamples: Int = 3,
        beaconRangingRetryLimit: Int = 2,
        beaconRangingRetryDelay: TimeInterval = 1,
        strongFarBeaconRSSIThreshold: Int = -82,
        backgroundExecution: BeaconScanBackgroundExecution = UIApplicationBeaconScanBackgroundExecution(),
        now: @escaping () -> Date = { Current.date() },
        isApplicationActive: @escaping () -> Bool = { UIApplication.shared.applicationState == .active },
        schedule: @escaping (TimeInterval, DispatchWorkItem) -> Void = {
            DispatchQueue.main.asyncAfter(deadline: .now() + $0, execute: $1)
        }
    ) {
        self.beaconVerificationTimeout = beaconVerificationTimeout
        self.opportunisticBeaconScanDuration = opportunisticBeaconScanDuration
        self.beaconExitReconciliationDuration = beaconExitReconciliationDuration
        self.beaconExitMinimumEmptySamples = beaconExitMinimumEmptySamples
        self.beaconRangingRetryLimit = beaconRangingRetryLimit
        self.beaconRangingRetryDelay = beaconRangingRetryDelay
        self.strongFarBeaconRSSIThreshold = strongFarBeaconRSSIThreshold
        self.backgroundExecution = backgroundExecution
        self.now = now
        self.isApplicationActive = isApplicationActive
        self.schedule = schedule
    }

    func ignoreNextState(for region: CLRegion) {
        ignoredNextRegions.insert(region)
    }

    func rearmBeaconEntryAfterIgnoredEvent(_ event: ZoneManagerEvent, reason: ZoneManagerIgnoreReason) {
        guard Current.isTestFlight,
              case let .region(region as CLBeaconRegion, .inside) = event.eventType,
              let previousZone = event.associatedZone,
              let currentZone = AppZone.zone(identifier: previousZone.identifier),
              currentZone.trackingEnabled,
              !currentZone.inRegion,
              currentZone.beaconRegion?.beaconIdentityConstraint == region.beaconIdentityConstraint,
              foregroundBeaconIdentifiersInside[region.identifier] == region.beaconIdentityConstraint,
              observedBeaconExits[region.identifier] != region.beaconIdentityConstraint else { return }

        switch reason {
        case .duringOneShot:
            beaconEntriesAwaitingRetryAfterOneShot[region.identifier] = region.beaconIdentityConstraint
        case .ignoredSSID:
            beaconEntriesBlockedBySSID[region.identifier] = region.beaconIdentityConstraint
        default:
            return
        }
    }

    func startForegroundBeaconScanning(in regions: Set<CLRegion>, manager: CLLocationManager) {
        startForegroundBeaconScanning(in: regions, zones: AppZone.trackedZones(), manager: manager)
    }

    func startForegroundBeaconScanning(in regions: Set<CLRegion>, zones: [AppZone], manager: CLLocationManager) {
        // Keep the new radio behaviour in beta until device validation is complete.
        guard Current.isTestFlight else { return }
        let zonesByIdentifier = Dictionary(uniqueKeysWithValues: zones.map { ($0.identifier, $0) })
        let desiredEntries = beaconEntries(in: regions, zonesByIdentifier: zonesByIdentifier)
        invalidateChangedBeaconEntries(desiredEntries, zonesByIdentifier: zonesByIdentifier, manager: manager)
        let identifiersToRemove = foregroundBeaconEntries.compactMap { identifier, entry in
            desiredEntries[identifier]?.constraint == entry.constraint ? nil : identifier
        }
        let removedConstraints = identifiersToRemove.compactMap { identifier in
            foregroundBeaconEntries.removeValue(forKey: identifier)?.constraint
        }

        for identifier in identifiersToRemove
            where pendingBeaconEntries[identifier] == nil && opportunisticBeaconEntries[identifier] == nil {
            beaconReconciliationStates.removeValue(forKey: identifier)
        }
        for constraint in Set(removedConstraints) {
            stopRangingIfUnused(constraint, manager: manager)
        }

        for (identifier, entry) in desiredEntries where foregroundBeaconEntries[identifier] == nil {
            let wasActive = hasActiveRangingEntry(for: entry.constraint)
            foregroundBeaconEntries[identifier] = entry
            startRangingIfNeeded(entry.constraint, wasActive: wasActive, manager: manager)
        }
    }

    func startBackgroundBeaconMonitoring(in regions: Set<CLRegion>, manager: CLLocationManager) {
        // Keep the new radio behaviour in beta until device validation is complete.
        guard Current.isTestFlight else { return }
        let desiredRegions = Dictionary(
            uniqueKeysWithValues: regions.compactMap { region -> (String, CLBeaconRegion)? in
                guard let beaconRegion = region as? CLBeaconRegion else { return nil }
                return (beaconRegion.identifier, beaconRegion)
            }
        )
        if desiredRegions.isEmpty {
            backgroundBeaconRegions.removeAll()
            stopOpportunisticBeaconScanning(manager: manager)
            return
        }
        let regionsAreUnchanged = sameBeaconRegions(backgroundBeaconRegions, desiredRegions)
        guard !regionsAreUnchanged || opportunisticBeaconEntries.isEmpty else { return }

        backgroundBeaconRegions = desiredRegions
        startOpportunisticBeaconScanning(
            in: Set(desiredRegions.values.map { $0 as CLRegion }),
            manager: manager
        )
        Current.Log.debug("Reconciled bounded background beacon ranging")
    }

    func stopBackgroundBeaconMonitoring(manager: CLLocationManager) {
        let wasMonitoring = !backgroundBeaconRegions.isEmpty
        backgroundBeaconRegions.removeAll()
        stopOpportunisticBeaconScanning(manager: manager)
        if wasMonitoring {
            Current.Log.debug("Stopped bounded background beacon ranging")
        }
    }

    func stopForegroundBeaconScanning(manager: CLLocationManager) {
        let entries = foregroundBeaconEntries
        foregroundBeaconEntries.removeAll()

        for identifier in entries.keys
            where pendingBeaconEntries[identifier] == nil && opportunisticBeaconEntries[identifier] == nil {
            beaconReconciliationStates.removeValue(forKey: identifier)
        }

        for constraint in Set(entries.values.map(\.constraint)) {
            stopRangingIfUnused(constraint, manager: manager)
        }
    }

    func startOpportunisticBeaconScanning(in regions: Set<CLRegion>, manager: CLLocationManager) {
        // Keep the new radio behaviour in beta until device validation is complete.
        guard Current.isTestFlight else { return }
        let entries = beaconEntries(in: regions)
        let requestedRegions = entries.mapValues(\.region)
        guard opportunisticBeaconScanTimeout == nil ||
            !sameBeaconRegions(opportunisticScanRegions, requestedRegions) else { return }

        invalidateChangedBeaconEntries(entries, manager: manager)
        stopOpportunisticBeaconScanning(manager: manager)
        guard !entries.isEmpty else { return }
        opportunisticScanRegions = requestedRegions
        let constraints = Set(entries.values.map(\.constraint))
        let activeConstraints = Set(constraints.filter { hasActiveRangingEntry(for: $0) })
        opportunisticBeaconEntries = entries
        beginBackgroundScanExecution(manager: manager)

        for constraint in constraints where hasActiveRangingEntry(for: constraint) {
            startRangingIfNeeded(constraint, wasActive: activeConstraints.contains(constraint), manager: manager)
        }

        guard !opportunisticBeaconEntries.isEmpty else { return }

        let timeout = DispatchWorkItem { [weak self, weak manager] in
            guard let self, let manager else { return }
            reconcileBeaconExits(manager: manager)
            stopOpportunisticBeaconScanning(manager: manager)
        }
        opportunisticBeaconScanTimeout = timeout
        schedule(opportunisticBeaconScanDuration, timeout)
    }

    private func stopOpportunisticBeaconScanning(manager: CLLocationManager) {
        opportunisticBeaconScanTimeout?.cancel()
        opportunisticBeaconScanTimeout = nil
        opportunisticScanRegions.removeAll()

        let entries = opportunisticBeaconEntries
        opportunisticBeaconEntries.removeAll()

        for identifier in entries.keys
            where foregroundBeaconEntries[identifier] == nil && pendingBeaconEntries[identifier] == nil {
            beaconReconciliationStates.removeValue(forKey: identifier)
        }
        for constraint in Set(entries.values.map(\.constraint)) {
            stopRangingIfUnused(constraint, manager: manager)
        }
        endBackgroundScanExecutionIfIdle()
    }

    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        delegate?.collector(self, didLog: .didError(error))
    }

    func locationManager(
        _ manager: CLLocationManager,
        monitoringDidFailFor region: CLRegion?,
        withError error: Error
    ) {
        delegate?.collector(self, didLog: .didFailMonitoring(region, error))
    }

    func locationManager(
        _ manager: CLLocationManager,
        didFailRangingFor beaconConstraint: CLBeaconIdentityConstraint,
        error: Error
    ) {
        delegate?.collector(self, didLog: .didFailRanging(beaconConstraint, error))

        guard hasActiveRangingEntry(for: beaconConstraint),
              beaconRangingRetryCounts[beaconConstraint, default: 0] < beaconRangingRetryLimit,
              beaconRangingRetryWorkItems[beaconConstraint] == nil else { return }

        beaconRangingRetryCounts[beaconConstraint, default: 0] += 1
        let retry = DispatchWorkItem { [weak self, weak manager] in
            guard let self else { return }
            beaconRangingRetryWorkItems.removeValue(forKey: beaconConstraint)
            guard hasActiveRangingEntry(for: beaconConstraint) else { return }
            manager?.startRangingBeacons(satisfying: beaconConstraint)
        }
        beaconRangingRetryWorkItems[beaconConstraint] = retry
        schedule(beaconRangingRetryDelay, retry)
    }

    func locationManager(
        _ manager: CLLocationManager,
        didStartMonitoringFor region: CLRegion
    ) {
        delegate?.collector(self, didLog: .didStartMonitoring(region))
    }

    func locationManager(
        _ manager: CLLocationManager,
        didDetermineState state: CLRegionState,
        for region: CLRegion
    ) {
        guard !ignoredNextRegions.contains(region) else {
            ignoredNextRegions.remove(region)
            return
        }

        let event = Self.event(for: region, state: state)

        if Current.isTestFlight, let beaconRegion = region as? CLBeaconRegion {
            // A queued callback for an old definition must not mutate the replacement's
            // owners or inside state, or deliver an exit for the current zone.
            if let zone = event.associatedZone {
                guard zone.beaconRegion?.beaconIdentityConstraint == beaconRegion.beaconIdentityConstraint else {
                    return
                }
            }
            switch state {
            case .inside:
                guard foregroundBeaconIdentifiersInside[beaconRegion.identifier] !=
                    beaconRegion.beaconIdentityConstraint else { return }
                verifyBeaconEntry(event, region: beaconRegion, manager: manager)
                return
            case .outside:
                cancelPendingBeaconEntry(for: beaconRegion, manager: manager)
                cancelOpportunisticBeaconEntry(for: beaconRegion, manager: manager)
                foregroundBeaconIdentifiersInside.removeValue(forKey: beaconRegion.identifier)
                if beaconEntriesAwaitingRetryAfterOneShot[beaconRegion.identifier] ==
                    beaconRegion.beaconIdentityConstraint {
                    beaconEntriesAwaitingRetryAfterOneShot.removeValue(forKey: beaconRegion.identifier)
                }
                if beaconEntriesBlockedBySSID[beaconRegion.identifier] == beaconRegion.beaconIdentityConstraint {
                    beaconEntriesBlockedBySSID.removeValue(forKey: beaconRegion.identifier)
                }
                if event.associatedZone?.beaconRegion?.beaconIdentityConstraint == beaconRegion
                    .beaconIdentityConstraint {
                    observedBeaconExits[beaconRegion.identifier] = beaconRegion.beaconIdentityConstraint
                }
            case .unknown:
                break
            }
        }

        delegate?.collector(self, didCollect: event)
    }

    func locationManager(
        _ manager: CLLocationManager,
        didRange beacons: [CLBeacon],
        satisfying beaconConstraint: CLBeaconIdentityConstraint
    ) {
        didRange(
            samples: beacons.map { RangedBeaconSample(proximity: $0.proximity, rssi: $0.rssi) },
            satisfying: beaconConstraint,
            manager: manager
        )
    }

    func didRange(
        samples: [RangedBeaconSample],
        satisfying beaconConstraint: CLBeaconIdentityConstraint,
        manager: CLLocationManager
    ) {
        beaconRangingRetryCounts.removeValue(forKey: beaconConstraint)
        beaconRangingRetryWorkItems.removeValue(forKey: beaconConstraint)?.cancel()

        let pendingIdentifiers = identifiers(in: pendingBeaconEntries, matching: beaconConstraint)
        let foregroundIdentifiers = identifiers(in: foregroundBeaconEntries, matching: beaconConstraint)
        let opportunisticIdentifiers = identifiers(in: opportunisticBeaconEntries, matching: beaconConstraint)
        let identifiers = Set(pendingIdentifiers + foregroundIdentifiers + opportunisticIdentifiers)
        guard !identifiers.isEmpty else { return }

        guard let detectedBeacon = samples.first(where: isBeaconInsideRange) else {
            if samples.isEmpty {
                reconcileEmptyBeaconSample(identifiers: Array(identifiers), manager: manager)
            } else {
                // A weak observation is not evidence of absence; require a new empty streak.
                identifiers.forEach { beaconReconciliationStates.removeValue(forKey: $0) }
            }
            return
        }

        identifiers.forEach { beaconReconciliationStates.removeValue(forKey: $0) }
        var events = [ZoneManagerEvent]()
        acceptPendingSamples(for: pendingIdentifiers, events: &events)
        acceptForegroundSamples(for: foregroundIdentifiers, events: &events)
        acceptOpportunisticSamples(for: opportunisticIdentifiers, events: &events)

        stopRangingIfUnused(beaconConstraint, manager: manager)

        let diagnostic = BeaconDiagnostic(
            proximity: Self.diagnosticProximity(detectedBeacon.proximity),
            rssi: detectedBeacon.rssi,
            isAppActive: isApplicationActive()
        )
        for event in events {
            var event = event
            event.beaconDiagnostic = diagnostic
            delegate?.collector(self, didCollect: event)
        }
        // Keep the execution assertion until every verified event has synchronously
        // crossed the delegate boundary that starts processing and delivery work.
        endBackgroundScanExecutionIfIdle()
    }

    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        // Location fixes do not start additional radio scans. Ranging is owned by
        // verified entries and foreground/background lifecycle handoffs.
        let event = ZoneManagerEvent(
            eventType: .locationChange(locations)
        )

        delegate?.collector(self, didCollect: event)
    }

    private func verifyBeaconEntry(
        _ event: ZoneManagerEvent,
        region: CLBeaconRegion,
        manager: CLLocationManager
    ) {
        let identifier = region.identifier
        let constraint = region.beaconIdentityConstraint

        // Repeated state delivery retains the original verification deadline.
        // A different beacon definition still replaces ownership below.
        guard pendingBeaconEntries[identifier]?.constraint != constraint else { return }

        if let pending = pendingBeaconEntries.removeValue(forKey: identifier) {
            pending.timeout.cancel()
            stopRangingIfUnused(pending.constraint, manager: manager)
        }

        let timeout = DispatchWorkItem { [weak self, weak manager] in
            guard let self,
                  let pending = pendingBeaconEntries.removeValue(forKey: identifier) else { return }

            if let manager {
                stopRangingIfUnused(pending.constraint, manager: manager)
            }
            endBackgroundScanExecutionIfIdle()
            delegate?.collector(
                self,
                didLog: .didIgnore(event, ZoneManagerIgnoreReason.beaconEntryNotVerified)
            )
        }

        let wasActive = hasActiveRangingEntry(for: constraint)
        pendingBeaconEntries[identifier] = PendingBeaconEntry(
            event: event,
            constraint: constraint,
            timeout: timeout
        )
        beginBackgroundScanExecution(manager: manager)
        guard pendingBeaconEntries[identifier] != nil else { return }
        startRangingIfNeeded(constraint, wasActive: wasActive, manager: manager)
        schedule(beaconVerificationTimeout, timeout)
    }

    private func cancelPendingBeaconEntry(for region: CLBeaconRegion, manager: CLLocationManager) {
        guard let pending = pendingBeaconEntries.removeValue(forKey: region.identifier) else { return }

        pending.timeout.cancel()
        stopRangingIfUnused(pending.constraint, manager: manager)
        endBackgroundScanExecutionIfIdle()
    }

    private func cancelOpportunisticBeaconEntry(for region: CLBeaconRegion, manager: CLLocationManager) {
        guard let entry = opportunisticBeaconEntries.removeValue(forKey: region.identifier) else { return }

        stopRangingIfUnused(entry.constraint, manager: manager)
        endBackgroundScanExecutionIfIdle()
    }

    private func beginBackgroundScanExecution(manager: CLLocationManager) {
        // Ranging alone does not keep a suspended app executable. Acquire the lease before
        // starting Core Location work so near samples can arrive during the bounded scan.
        backgroundExecution.begin { [weak self, weak manager] in
            guard let self, let manager else { return }

            let pendingEntries = pendingBeaconEntries
            let constraints = Set(pendingEntries.values.map(\.constraint))
            for pending in pendingEntries.values {
                pending.timeout.cancel()
                delegate?.collector(
                    self,
                    didLog: .didIgnore(pending.event, ZoneManagerIgnoreReason.beaconEntryBackgroundLeaseExpired)
                )
            }
            pendingBeaconEntries.removeAll()
            for constraint in constraints {
                stopRangingIfUnused(constraint, manager: manager)
            }
            stopOpportunisticBeaconScanning(manager: manager)
        }
    }

    private func endBackgroundScanExecutionIfIdle() {
        guard pendingBeaconEntries.isEmpty, opportunisticBeaconEntries.isEmpty else {
            return
        }
        backgroundExecution.end()
    }

    private func reconcileEmptyBeaconSample(identifiers: [String], manager: CLLocationManager) {
        let now = now()

        for identifier in Set(identifiers) where foregroundBeaconIdentifiersInside[identifier] != nil {
            var state = beaconReconciliationStates[identifier] ?? BeaconReconciliationState()
            state.emptySampleCount += 1
            state.firstEmptySampleAt = state.firstEmptySampleAt ?? now
            beaconReconciliationStates[identifier] = state
        }

        reconcileBeaconExits(manager: manager, now: now)
    }

    private func reconcileBeaconExits(manager: CLLocationManager, now: Date? = nil) {
        let now = now ?? self.now()
        let identifiersToExit = beaconReconciliationStates.compactMap { identifier, state -> String? in
            guard state.emptySampleCount >= beaconExitMinimumEmptySamples,
                  let firstEmptySampleAt = state.firstEmptySampleAt,
                  now.timeIntervalSince(firstEmptySampleAt) >= beaconExitReconciliationDuration,
                  foregroundBeaconIdentifiersInside[identifier] != nil,
                  foregroundBeaconEntries[identifier] != nil ||
                  opportunisticBeaconEntries[identifier] != nil else { return nil }

            return identifier
        }

        for identifier in identifiersToExit {
            guard let entry = foregroundBeaconEntries[identifier] ??
                opportunisticBeaconEntries[identifier] else { continue }

            // Empty ranging samples are not proof of departure at the edge of range.
            // Keep our inside state until Core Location confirms an outside state.
            beaconReconciliationStates.removeValue(forKey: identifier)
            manager.requestState(for: entry.region)
        }
    }

    private func beaconEntries(
        in regions: Set<CLRegion>,
        zonesByIdentifier: [String: AppZone]? = nil
    ) -> [String: ForegroundBeaconEntry] {
        Dictionary(uniqueKeysWithValues: regions.compactMap { region -> (String, ForegroundBeaconEntry)? in
            guard let beaconRegion = region as? CLBeaconRegion else { return nil }
            let event = Self.event(for: beaconRegion, state: .inside, zonesByIdentifier: zonesByIdentifier)
            guard event.associatedZone != nil else { return nil }
            return (
                beaconRegion.identifier,
                ForegroundBeaconEntry(
                    event: event,
                    region: beaconRegion,
                    constraint: beaconRegion.beaconIdentityConstraint
                )
            )
        })
    }

    private func sameBeaconRegions(
        _ lhs: [String: CLBeaconRegion],
        _ rhs: [String: CLBeaconRegion]
    ) -> Bool {
        lhs.count == rhs.count && lhs.allSatisfy { identifier, region in
            rhs[identifier]?.beaconIdentityConstraint == region.beaconIdentityConstraint
        }
    }

    private func identifiers(
        in entries: [String: PendingBeaconEntry],
        matching constraint: CLBeaconIdentityConstraint
    ) -> [String] {
        entries.compactMap { $0.value.constraint == constraint ? $0.key : nil }
    }

    private func identifiers(
        in entries: [String: ForegroundBeaconEntry],
        matching constraint: CLBeaconIdentityConstraint
    ) -> [String] {
        entries.compactMap { $0.value.constraint == constraint ? $0.key : nil }
    }

    private func acceptPendingSamples(for identifiers: [String], events: inout [ZoneManagerEvent]) {
        for identifier in identifiers {
            guard let pending = pendingBeaconEntries.removeValue(forKey: identifier) else { continue }
            pending.timeout.cancel()
            acceptCurrentSample(for: identifier, event: pending.event, events: &events)
        }
    }

    private func acceptForegroundSamples(for identifiers: [String], events: inout [ZoneManagerEvent]) {
        for identifier in identifiers {
            guard let foreground = foregroundBeaconEntries[identifier] else { continue }
            acceptCurrentSample(for: identifier, event: foreground.event, events: &events)
        }
    }

    private func acceptOpportunisticSamples(for identifiers: [String], events: inout [ZoneManagerEvent]) {
        for identifier in identifiers {
            guard let opportunistic = opportunisticBeaconEntries.removeValue(forKey: identifier) else { continue }
            acceptCurrentSample(for: identifier, event: opportunistic.event, events: &events)
            if foregroundBeaconEntries[identifier] == nil, pendingBeaconEntries[identifier] == nil {
                beaconReconciliationStates.removeValue(forKey: identifier)
            }
        }
    }

    private func acceptCurrentSample(
        for identifier: String,
        event: ZoneManagerEvent,
        events: inout [ZoneManagerEvent]
    ) {
        // Database observation may still be queued behind this radio callback. Validate
        // its evidence against the authoritative row before latching or emitting entry.
        guard Current.settingsStore.locationSources.zone,
              let previousZone = event.associatedZone,
              let currentZone = AppZone.zone(identifier: previousZone.identifier),
              currentZone.trackingEnabled,
              let currentRegion = currentZone.beaconRegion,
              case let .region(sampledRegion as CLBeaconRegion, _) = event.eventType,
              currentRegion.beaconIdentityConstraint == sampledRegion.beaconIdentityConstraint else { return }

        if foregroundBeaconIdentifiersInside[identifier] == sampledRegion.beaconIdentityConstraint {
            if beaconEntriesAwaitingRetryAfterOneShot[identifier] == sampledRegion.beaconIdentityConstraint {
                guard !Current.isPerformingSingleShotLocationQuery else { return }
                beaconEntriesAwaitingRetryAfterOneShot.removeValue(forKey: identifier)
            } else if beaconEntriesBlockedBySSID[identifier] == sampledRegion.beaconIdentityConstraint {
                if let ssid = Current.connectivity.lastKnownNetworkState().ssid,
                   currentZone.ssidFilter.contains(ssid) { return }
                beaconEntriesBlockedBySSID.removeValue(forKey: identifier)
            } else {
                return
            }
            foregroundBeaconIdentifiersInside.removeValue(forKey: identifier)
        }
        // Retry reasons belong to the entry being accepted, not a future entry.
        beaconEntriesAwaitingRetryAfterOneShot.removeValue(forKey: identifier)
        beaconEntriesBlockedBySSID.removeValue(forKey: identifier)
        // An observed exit is newer than the stored row while its processor write is pending.
        // It survives radio-owner handoffs and is consumed only by a matching usable sample.
        let wasOutside = observedBeaconExits.removeValue(forKey: identifier) == sampledRegion.beaconIdentityConstraint
        foregroundBeaconIdentifiersInside[identifier] = sampledRegion.beaconIdentityConstraint
        var event = event
        event.associatedZone = currentZone
        guard wasOutside || !currentZone.inRegion,
              !events.contains(event) else { return }
        events.append(event)
    }

    private func invalidateChangedBeaconEntries(
        _ desiredEntries: [String: ForegroundBeaconEntry],
        zonesByIdentifier: [String: AppZone]? = nil,
        manager: CLLocationManager
    ) {
        foregroundBeaconIdentifiersInside = foregroundBeaconIdentifiersInside.filter { identifier, constraint in
            let zone = zonesByIdentifier?[identifier] ??
                (zonesByIdentifier == nil ? AppZone.zone(identifier: identifier) : nil)
            guard let zone, zone.trackingEnabled else { return false }
            return zone.beaconRegion?.beaconIdentityConstraint == constraint
        }
        beaconEntriesAwaitingRetryAfterOneShot = beaconEntriesAwaitingRetryAfterOneShot.filter {
            foregroundBeaconIdentifiersInside[$0.key] == $0.value
        }
        beaconEntriesBlockedBySSID = beaconEntriesBlockedBySSID.filter {
            foregroundBeaconIdentifiersInside[$0.key] == $0.value
        }
        observedBeaconExits = observedBeaconExits.filter { identifier, constraint in
            let zone = zonesByIdentifier?[identifier] ??
                (zonesByIdentifier == nil ? AppZone.zone(identifier: identifier) : nil)
            guard let zone, zone.trackingEnabled else { return false }
            return zone.beaconRegion?.beaconIdentityConstraint == constraint
        }
        var removedConstraints = Set<CLBeaconIdentityConstraint>()
        for (identifier, desired) in desiredEntries {
            let constraints = [
                pendingBeaconEntries[identifier]?.constraint,
                foregroundBeaconEntries[identifier]?.constraint,
                opportunisticBeaconEntries[identifier]?.constraint,
            ].compactMap { $0 }
            guard constraints.contains(where: { $0 != desired.constraint }) else { continue }

            if let pending = pendingBeaconEntries[identifier], pending.constraint != desired.constraint {
                pending.timeout.cancel()
                pendingBeaconEntries.removeValue(forKey: identifier)
                removedConstraints.insert(pending.constraint)
            }
            if let entry = foregroundBeaconEntries[identifier], entry.constraint != desired.constraint {
                foregroundBeaconEntries.removeValue(forKey: identifier)
                removedConstraints.insert(entry.constraint)
            }
            if let entry = opportunisticBeaconEntries[identifier], entry.constraint != desired.constraint {
                opportunisticBeaconEntries.removeValue(forKey: identifier)
                removedConstraints.insert(entry.constraint)
            }
            foregroundBeaconIdentifiersInside.removeValue(forKey: identifier)
            beaconReconciliationStates.removeValue(forKey: identifier)
        }
        for constraint in removedConstraints {
            stopRangingIfUnused(constraint, manager: manager)
        }
        endBackgroundScanExecutionIfIdle()
    }

    private func startRangingIfNeeded(
        _ constraint: CLBeaconIdentityConstraint,
        wasActive: Bool,
        manager: CLLocationManager
    ) {
        guard !wasActive else { return }
        clearRangingRetryState(for: constraint)
        manager.startRangingBeacons(satisfying: constraint)
    }

    private func stopRangingIfUnused(
        _ constraint: CLBeaconIdentityConstraint,
        manager: CLLocationManager
    ) {
        guard !hasActiveRangingEntry(for: constraint) else { return }
        clearRangingRetryState(for: constraint)
        manager.stopRangingBeacons(satisfying: constraint)
    }

    private func clearRangingRetryState(for constraint: CLBeaconIdentityConstraint) {
        beaconRangingRetryCounts.removeValue(forKey: constraint)
        beaconRangingRetryWorkItems.removeValue(forKey: constraint)?.cancel()
    }

    private func isBeaconInsideRange(_ beacon: RangedBeaconSample) -> Bool {
        guard beacon.rssi != 0 else { return false }

        switch beacon.proximity {
        case .immediate, .near:
            return true
        // Core Location can briefly classify a physically close beacon as `.far` while RSSI stabilizes.
        // Accept only a strong far sample so background Entry does not depend on a later `.near` callback.
        case .far:
            return beacon.rssi >= strongFarBeaconRSSIThreshold
        case .unknown:
            return false
        @unknown default:
            return false
        }
    }

    private static func diagnosticProximity(_ proximity: CLProximity) -> String {
        switch proximity {
        case .immediate:
            return "immediate"
        case .near:
            return "near"
        case .far:
            return "far"
        case .unknown:
            return "unknown"
        @unknown default:
            return "unknown"
        }
    }

    private func hasActiveRangingEntry(for constraint: CLBeaconIdentityConstraint) -> Bool {
        pendingBeaconEntries.values.contains { $0.constraint == constraint } ||
            foregroundBeaconEntries.values.contains { $0.constraint == constraint } ||
            opportunisticBeaconEntries.values.contains { $0.constraint == constraint }
    }

    private static func event(
        for region: CLRegion,
        state: CLRegionState,
        zonesByIdentifier: [String: AppZone]? = nil
    ) -> ZoneManagerEvent {
        // regions for small zones are suffixed with "@<angle>"; the zone's
        // identifier is the prefix
        let baseIdentifier = region.identifier.components(separatedBy: "@").first ?? region.identifier
        let zone: AppZone?
        if let zonesByIdentifier {
            zone = zonesByIdentifier[region.identifier] ?? zonesByIdentifier[baseIdentifier]
        } else {
            var storedZone = AppZone.zone(identifier: region.identifier)
            if storedZone == nil, baseIdentifier != region.identifier {
                storedZone = AppZone.zone(identifier: baseIdentifier)
            }
            zone = storedZone
        }

        return ZoneManagerEvent(
            eventType: .region(region, state),
            associatedZone: zone
        )
    }
}
