import CoreLocation
import Foundation
import PromiseKit
import Shared

protocol ZoneManagerProcessorDelegate: AnyObject {
    func processor(_ processor: ZoneManagerProcessor, didLog state: ZoneManagerState)
}

protocol ZoneManagerProcessor: AnyObject {
    var delegate: ZoneManagerProcessorDelegate? { get set }

    func perform(event: ZoneManagerEvent) -> Promise<Void>
    func resetExitReporting(for region: CLRegion)
}

private struct ZoneManagerProcessorQueue {
    private var queue: [(ZoneManagerEvent, Resolver<Void>)] = []

    mutating func add(event: ZoneManagerEvent) -> Promise<Void> {
        let (promise, resolver) = Promise<Void>.pending()
        queue.insert((event, resolver), at: 0)
        return promise
    }

    mutating func pop() -> (ZoneManagerEvent, Resolver<Void>)? {
        queue.popLast()
    }
}

class ZoneManagerProcessorImpl: ZoneManagerProcessor {
    weak var delegate: ZoneManagerProcessorDelegate?

    var accuracyFuzzers: [ZoneManagerAccuracyFuzzer] = [
        ZoneManagerAccuracyFuzzerMultiZone(),
        ZoneManagerAccuracyFuzzerRegionEnter(),
        ZoneManagerAccuracyFuzzerMultiRegionOverlap(),
    ]

    private var queue = ZoneManagerProcessorQueue()
    private var currentEvent: ZoneManagerEvent?
    private var lastUpdate: Date = .distantPast
    private var reportedMultiRegionExits = [String: Date]()

    static let multiRegionExitDeduplicationInterval: TimeInterval = 5 * 60

    var onCompletedEvent: (() -> Void)?

    func perform(event: ZoneManagerEvent) -> Promise<Void> {
        let promise = queue.add(event: event)
        processNextEvent()
        return promise
    }

    func resetExitReporting(for region: CLRegion) {
        let zoneIdentifier = region.identifier.components(separatedBy: "@").first ?? region.identifier
        reportedMultiRegionExits[zoneIdentifier] = nil
    }

    private func processNextEvent() {
        guard currentEvent == nil else { return }
        guard let (event, resolver) = queue.pop() else { return }

        currentEvent = event
        var submittedLocation: CLLocation?

        firstly {
            evaluate(event: event)
        }.tap { result in
            switch result {
            case .fulfilled:
                self.delegate?.processor(self, didLog: .didReceive(event))
            case let .rejected(error):
                self.delegate?.processor(self, didLog: .didIgnore(event, error))
            }
        }.then { [accuracyFuzzers] in
            Current.backgroundTask(withName: event.backgroundTaskDescription) { remaining in
                let trigger = event.asTrigger()
                return firstly { () -> Promise<CLLocation?> in
                    if event.shouldOneShotLocation {
                        return Current.location.oneShotLocation(trigger, remaining)
                            .map { .some($0) }
                    } else {
                        return .value(event.associatedLocation)
                    }
                }.map { location -> (fuzzed: CLLocation?, raw: CLLocation?) in
                    if let location {
                        return (accuracyFuzzers.fuzz(location: location, for: event), location)
                    } else {
                        return (nil, nil)
                    }
                }.then { (location: (fuzzed: CLLocation?, raw: CLLocation?)) -> Promise<Void> in
                    submittedLocation = location.fuzzed
                    return when(fulfilled: Current.apis.map { api in
                        api.SubmitLocation(
                            updateType: trigger,
                            location: location.fuzzed,
                            rawLocation: location.raw,
                            zone: event.associatedZone
                        )
                    })
                }
            }
        }.tap { [self] result in
            if result.isFulfilled {
                // only considered an update if it happened
                lastUpdate = Current.date()

                if event.isMultiRegionExit, let zone = event.associatedZone, let submittedLocation,
                   !zone.circularRegion.containsWithAccuracy(submittedLocation) {
                    reportedMultiRegionExits[zone.identifier] = Current.date()
                }
            }

            onCompletedEvent?()
            currentEvent = nil
            processNextEvent()
        }.pipe(
            to: resolver.resolve
        )
    }

    private static func ignore(_ error: ZoneManagerIgnoreReason) -> Promise<Void> {
        .init(error: error)
    }

    private func evaluate(event: ZoneManagerEvent) -> Promise<Void> {
        if case .region(_, .inside) = event.eventType, let zone = event.associatedZone {
            reportedMultiRegionExits[zone.identifier] = nil
        }

        guard !Current.isPerformingSingleShotLocationQuery else {
            // never do any processing while actively pulling
            return Self.ignore(.duringOneShot)
        }

        if event.isMultiRegionExit, let zone = event.associatedZone,
           let reportedAt = reportedMultiRegionExits[zone.identifier],
           Current.date().timeIntervalSince(reportedAt) < Self.multiRegionExitDeduplicationInterval {
            return Self.ignore(.zoneAlreadyExited)
        }

        switch event.eventType {
        case let .locationChange(locations):
            return Self.evaluateLocationChangeEvent(
                locations: locations,
                lastUpdate: lastUpdate
            )
        case let .region(region, state):
            return Self.evaluateRegionEvent(
                region: region,
                state: state,
                zone: event.associatedZone
            )
        }
    }

    private static func evaluateLocationChangeEvent(locations: [CLLocation], lastUpdate: Date) -> Promise<Void> {
        if locations.isEmpty {
            return ignore(.locationMissingEntries)
        }

        if Current.date().timeIntervalSince(lastUpdate) < 30.0 {
            return ignore(.recentlyUpdated)
        }

        if let lastLocation = locations.last,
           Current.date().timeIntervalSince(lastLocation.timestamp) > 180.0,
           Current.isCatalyst == false {
            // if we're just being tangentially told about locations because of creating the location manager,
            // we want to ignore it in favor if manually getting location in a non-this-class code path
            // on Catalyst we allow this to trigger a location change because region monitoring is largely unreliable
            return ignore(.locationUpdateTooOld)
        }

        return .value(())
    }

    private static func evaluateRegionEvent(region: CLRegion, state: CLRegionState, zone: AppZone?) -> Promise<Void> {
        guard state != .unknown else {
            return ignore(.unknownRegionState)
        }

        guard let zone else {
            return ignore(.unknownRegion)
        }

        guard zone.trackingEnabled else {
            // Do nothing in case we don't want to trigger an enter event
            return ignore(.zoneDisabled)
        }

        return Guarantee<String?> { seal in
            Task {
                await seal(Current.connectivity.currentWiFiSSID())
            }
        }.then { currentSSID -> Promise<Void> in
            if let currentSSID, zone.ssidFilter.contains(currentSSID) {
                // If current SSID is in the filter list stop processing region event.
                // This is to cut down on false exits.
                // https://github.com/home-assistant/iOS/issues/32
                return ignore(.ignoredSSID(currentSSID))
            }

            if let beaconRegion = region as? CLBeaconRegion {
                guard zone.setInRegion(state == .inside, ifBeaconMatches: beaconRegion.beaconIdentityConstraint) else {
                    return ignore(.beaconDefinitionChanged)
                }
            } else {
                zone.setInRegion(state == .inside)
            }

            // Preserve the existing location contract: a beacon exit has no GPS or
            // location_name and must not replace the device tracker with unknown.
            if region is CLBeaconRegion, state == .outside {
                return ignore(.beaconExitIgnored)
            }

            if region is CLBeaconRegion, zone.isPassive {
                // A beacon has no position of its own, so the update would report the zone's center
                // as the device location, which can put the tracker in an overlapping zone like home.
                // Passive zones are only for automations: the zone event fired by ZoneManager is enough.
                return ignore(.passiveBeaconIgnored)
            }

            return .value(())
        }
    }
}
