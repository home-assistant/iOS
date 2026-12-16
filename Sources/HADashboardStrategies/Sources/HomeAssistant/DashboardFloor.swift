import Foundation
import HADashboardKit

/// A floor: the frontend's `FloorRegistryEntry`.
public struct DashboardFloor: Equatable, Sendable {
    public let floorId: String
    public let name: String
    public let icon: String?
    public let level: Int?

    public init(floorId: String, name: String, icon: String? = nil, level: Int? = nil) {
        self.floorId = floorId
        self.name = name
        self.icon = icon
        self.level = level
    }

    /// The floor's own icon, else the one for its level: the frontend's `floorDefaultIcon`.
    public var displayIcon: String {
        if let icon, !icon.isEmpty {
            return icon
        }
        switch level {
        case 0: return "mdi:home-floor-0"
        case 1: return "mdi:home-floor-1"
        case 2: return "mdi:home-floor-2"
        case 3: return "mdi:home-floor-3"
        case -1: return "mdi:home-floor-negative-1"
        default: return "mdi:home"
        }
    }

    /// Reads the reply to `config/floor_registry/list`, in the order the user arranged the floors.
    public static func list(from value: HADashboardValue) -> [DashboardFloor] {
        (value.arrayValue ?? []).compactMap { entry in
            guard let floorId = entry["floor_id"]?.stringValue else {
                return nil
            }
            return DashboardFloor(
                floorId: floorId,
                name: entry["name"]?.stringValue ?? floorId,
                icon: entry["icon"]?.stringValue,
                level: entry["level"]?.intValue
            )
        }
    }
}
