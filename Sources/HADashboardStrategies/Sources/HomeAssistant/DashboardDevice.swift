import Foundation
import HADashboardKit

/// A device: the part of the frontend's `DeviceRegistryEntry` a dashboard reads.
public struct DashboardDevice: Equatable, Sendable {
    public let id: String
    public let name: String?
    public let nameByUser: String?
    public let areaId: String?
    public let parentDeviceId: String?
    /// A service rather than a device in a place (`entry_type: service`), which has no area.
    public let isService: Bool

    public init(
        id: String,
        name: String? = nil,
        nameByUser: String? = nil,
        areaId: String? = nil,
        parentDeviceId: String? = nil,
        isService: Bool = false
    ) {
        self.id = id
        self.name = name
        self.nameByUser = nameByUser
        self.areaId = areaId
        self.parentDeviceId = parentDeviceId
        self.isService = isService
    }

    /// The name to show: the one the user gave, else the device's own. The frontend's
    /// `computeDeviceName`.
    public var displayName: String? {
        let name = (nameByUser?.isEmpty == false ? nameByUser : name)?.trimmingCharacters(in: .whitespaces)
        return name?.isEmpty == false ? name : nil
    }

    /// Reads the reply to `config/device_registry/list`.
    public static func list(from value: HADashboardValue) -> [DashboardDevice] {
        (value.arrayValue ?? []).compactMap { entry in
            guard let id = entry["id"]?.stringValue else {
                return nil
            }
            return DashboardDevice(
                id: id,
                name: entry["name"]?.stringValue,
                nameByUser: entry["name_by_user"]?.stringValue,
                areaId: entry["area_id"]?.stringValue,
                parentDeviceId: entry["parent_device_id"]?.stringValue,
                isService: entry["entry_type"]?.stringValue == "service"
            )
        }
    }
}
