import Foundation

/// Something with a place on the map: a zone, or an entity that says where it is.
public struct MapPlace: Identifiable, Equatable, Sendable {
    public enum Kind: String, Sendable {
        case entity
        case zone
    }

    /// The colour a place is drawn in, as the frontend's `entityMapColor` and `zoneColor` give it.
    public enum Color: Equatable, Sendable {
        /// `--primary-color`: the home zone.
        case primary
        /// `--secondary-text-color`: a passive zone.
        case secondaryText
        /// `--color-N`, N from 1 to 54.
        case palette(Int)
    }

    public let entityId: String
    public let kind: Kind
    public let name: String
    /// What its marker says: an entity's first three initials, a zone's first two.
    public let label: String
    public let latitude: Double
    public let longitude: Double
    /// A zone's radius, or how far off an entity's position may be, in metres.
    public let radius: Double?
    public let isPassive: Bool
    public let color: Color
    /// A zone's own icon, as the server names it.
    public let icon: String?

    public var id: String { entityId }

    public init(
        entityId: String,
        kind: Kind,
        name: String,
        label: String,
        latitude: Double,
        longitude: Double,
        radius: Double? = nil,
        isPassive: Bool = false,
        color: Color = .palette(1),
        icon: String? = nil
    ) {
        self.entityId = entityId
        self.kind = kind
        self.name = name
        self.label = label
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
        self.isPassive = isPassive
        self.color = color
        self.icon = icon
    }
}
