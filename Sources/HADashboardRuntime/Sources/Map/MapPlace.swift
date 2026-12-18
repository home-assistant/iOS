import Foundation

/// Something the map of the home shows: an entity where it is, or a zone.
public struct MapPlace: Identifiable, Equatable, Sendable {
    public enum Kind: String, Sendable {
        case entity
        case zone
    }

    public let entityId: String
    public let kind: Kind
    public let name: String
    /// What its marker says: a person's initials, an entity's first letters.
    public let label: String
    public let latitude: Double
    public let longitude: Double
    /// How far it may be from there, in metres, or a zone's radius.
    public let radius: Double?
    /// A zone that only tracks, without taking people in it: drawn lighter.
    public let isPassive: Bool

    public var id: String { entityId }

    public init(
        entityId: String,
        kind: Kind,
        name: String,
        label: String,
        latitude: Double,
        longitude: Double,
        radius: Double? = nil,
        isPassive: Bool = false
    ) {
        self.entityId = entityId
        self.kind = kind
        self.name = name
        self.label = label
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
        self.isPassive = isPassive
    }
}
