import Foundation
import HADashboardKit

/// An area: the frontend's `AreaRegistryEntry`.
public struct DashboardArea: Equatable, Sendable {
    public let areaId: String
    public let name: String
    public let icon: String?
    public let floorId: String?
    public let picture: String?
    /// The sensor the user picked as the area's temperature.
    public let temperatureEntityId: String?
    /// The sensor the user picked as the area's humidity.
    public let humidityEntityId: String?

    public init(
        areaId: String,
        name: String,
        icon: String? = nil,
        floorId: String? = nil,
        picture: String? = nil,
        temperatureEntityId: String? = nil,
        humidityEntityId: String? = nil
    ) {
        self.areaId = areaId
        self.name = name
        self.icon = icon
        self.floorId = floorId
        self.picture = picture
        self.temperatureEntityId = temperatureEntityId
        self.humidityEntityId = humidityEntityId
    }

    /// Reads the reply to `config/area_registry/list`, in the order the user arranged the areas.
    public static func list(from value: HADashboardValue) -> [DashboardArea] {
        (value.arrayValue ?? []).compactMap { entry in
            guard let areaId = entry["area_id"]?.stringValue else {
                return nil
            }
            return DashboardArea(
                areaId: areaId,
                name: entry["name"]?.stringValue ?? areaId,
                icon: entry["icon"]?.stringValue,
                floorId: entry["floor_id"]?.stringValue,
                picture: entry["picture"]?.stringValue,
                temperatureEntityId: entry["temperature_entity_id"]?.stringValue,
                humidityEntityId: entry["humidity_entity_id"]?.stringValue
            )
        }
    }
}
