import CoreLocation
import Foundation
import Shared

struct ZoneManagerEvent: Equatable, CustomStringConvertible {
    enum EventType: Equatable, CustomStringConvertible {
        case region(CLRegion, CLRegionState)
        case locationChange([CLLocation])

        var description: String {
            switch self {
            case let .region(region, state):
                let readableState = { () -> String in
                    switch state {
                    case .inside:
                        return "inside"
                    case .outside:
                        return "outside"
                    case .unknown:
                        return "unknown"
                    }
                }()
                return "region(\(region), \(readableState))"
            case let .locationChange(locations):
                return "locationChange(\(locations))"
            }
        }
    }

    var eventType: EventType
    var associatedZone: AppZone?
    var beaconDiagnostic: BeaconDiagnostic?
    var beaconEntryGeneration: UUID?

    init(
        eventType: ZoneManagerEvent.EventType,
        associatedZone: AppZone? = nil,
        beaconDiagnostic: BeaconDiagnostic? = nil,
        beaconEntryGeneration: UUID? = nil
    ) {
        self.eventType = eventType
        self.associatedZone = associatedZone
        self.beaconDiagnostic = beaconDiagnostic
        self.beaconEntryGeneration = beaconEntryGeneration
    }

    static func == (lhs: ZoneManagerEvent, rhs: ZoneManagerEvent) -> Bool {
        lhs.eventType == rhs.eventType &&
            lhs.associatedZone?.identifier == rhs.associatedZone?.identifier
    }

    var description: String {
        var attributes = [String]()

        attributes.append(String(describing: eventType))

        if let zone = associatedZone {
            attributes.append(zone.identifier)
        }

        if let beaconDiagnostic {
            attributes.append("ranging proximity=\(beaconDiagnostic.proximity) rssi=\(beaconDiagnostic.rssi)")
            attributes.append("appActive=\(beaconDiagnostic.isAppActive)")
        }

        return "ZoneManagerEvent(\(attributes.joined(separator: ", ")))"
    }

    var shouldOneShotLocation: Bool {
        switch eventType {
        case let .region(region, _) where region is CLBeaconRegion:
            return false
        default:
            return true
        }
    }

    var associatedLocation: CLLocation? {
        switch eventType {
        case let .locationChange(locations):
            return locations.last
        case .region:
            return nil
        }
    }

    var isMultiRegionExit: Bool {
        guard case let .region(region as CLCircularRegion, .outside) = eventType, let associatedZone else {
            return false
        }
        return region.identifier != associatedZone.identifier
    }

    var backgroundTaskDescription: String {
        "bg-loc-event-" + {
            switch eventType {
            case .locationChange:
                return "location-change"
            case let .region(region, _):
                return "region-\(region.identifier)"
            }
        }()
    }

    func asTrigger() -> LocationUpdateTrigger {
        switch eventType {
        case let .region(region, state):
            let isBeacon = region is CLBeaconRegion

            switch state {
            case .inside:
                return isBeacon ? .BeaconRegionEnter : .GPSRegionEnter
            case .outside:
                return isBeacon ? .BeaconRegionExit : .GPSRegionExit
            case .unknown:
                return .Unknown
            }
        case .locationChange:
            return .SignificantLocationUpdate
        }
    }
}
