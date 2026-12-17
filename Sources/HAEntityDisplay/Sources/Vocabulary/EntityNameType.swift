import Foundation

/// The names around an entity that a state content can ask for, the frontend's `EntityNameType`
/// as `state-display` uses it (`NAME_CONTENT_TYPES`).
public enum EntityNameType: String, CaseIterable, Hashable, Sendable {
    case device
    case parentDevice = "parent_device"
    case area
    case floor
}
