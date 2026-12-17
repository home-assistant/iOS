import Foundation

/// The content names `state-display` gives a meaning of its own. Any other name is the name of an
/// attribute of the entity.
public enum StateContentKey: String, CaseIterable, Hashable, Sendable {
    /// The state of the entity.
    case state
    /// The name the caller passes in, usually the entity's.
    case name
    /// The entity id as it is.
    case entityId = "entity-id"
    case deviceName = "device_name"
    case parentDeviceName = "parent_device_name"
    case areaName = "area_name"
    case floorName = "floor_name"
    /// How long ago the state last changed.
    case lastChanged = "last_changed"
    /// How long ago the state or an attribute last changed.
    case lastUpdated = "last_updated"
    /// The spelling older dashboards use for `last_changed`.
    case lastChangedLegacy = "last-changed"
    /// The spelling older dashboards use for `last_updated`.
    case lastUpdatedLegacy = "last-updated"
    /// How long ago an automation or script last ran, from the attribute of that name.
    case lastTriggered = "last_triggered"
    /// The time left on a timer.
    case remainingTime = "remaining_time"
    /// Where an update entity is: up to date, available, or how far along the install is.
    case installStatus = "install_status"
    /// The moment an `input_datetime` holds, from its `timestamp` attribute in seconds.
    case timestamp

    /// The name of the kind of name a content asks for, the frontend's `NAME_CONTENT_TYPES`.
    var nameType: EntityNameType? {
        switch self {
        case .deviceName: return .device
        case .parentDeviceName: return .parentDevice
        case .areaName: return .area
        case .floorName: return .floor
        default: return nil
        }
    }
}
