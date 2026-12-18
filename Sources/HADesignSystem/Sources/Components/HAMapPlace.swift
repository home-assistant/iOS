#if !os(watchOS)
import SwiftUI

/// Something an ``HAMap`` shows: a marker where an entity is, or a zone's circle.
public struct HAMapPlace: Identifiable, Equatable {
    public let id: String
    public let name: String
    /// What a marker says: a person's initials.
    public let label: String
    public let latitude: Double
    public let longitude: Double
    /// How far it may be from there in metres, drawn as a circle around a marker; a zone's
    /// radius.
    public let radius: Double?
    public let isZone: Bool
    /// A zone that only tracks: drawn lighter.
    public let isPassive: Bool
    public let color: Color

    public init(
        id: String,
        name: String,
        label: String,
        latitude: Double,
        longitude: Double,
        radius: Double? = nil,
        isZone: Bool = false,
        isPassive: Bool = false,
        color: Color = .haPrimary
    ) {
        self.id = id
        self.name = name
        self.label = label
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
        self.isZone = isZone
        self.isPassive = isPassive
        self.color = color
    }
}
#endif
