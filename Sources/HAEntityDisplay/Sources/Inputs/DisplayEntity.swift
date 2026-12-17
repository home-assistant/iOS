import Foundation

/// An entity as plain values, the frontend's `HassEntity` reduced to what decides how it reads.
public struct DisplayEntity {
    public var entityId: String
    public var state: String
    /// The attributes as `JSONSerialization` produces them: `NSNumber`, `String`, `NSNull`, arrays
    /// and dictionaries.
    public var attributes: [String: Any]
    /// When the state last changed. Only the `last_changed` state content reads it.
    public var lastChanged: Date?
    /// When the state or an attribute last changed. Only the `last_updated` state content reads it.
    public var lastUpdated: Date?

    public init(
        entityId: String,
        state: String,
        attributes: [String: Any] = [:],
        lastChanged: Date? = nil,
        lastUpdated: Date? = nil
    ) {
        self.entityId = entityId
        self.state = state
        self.attributes = attributes
        self.lastChanged = lastChanged
        self.lastUpdated = lastUpdated
    }

    /// The part of the entity id before the dot, the frontend's `computeDomain`.
    public var domain: String {
        EntityDomain.domain(ofEntityId: entityId)
    }
}
