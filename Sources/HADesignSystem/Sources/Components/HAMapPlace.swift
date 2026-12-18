#if !os(watchOS)
import HAIconic
import SwiftUI

/// Something drawn on an ``HAMap``: an entity's pin, or a zone's marker with its radius.
public struct HAMapPlace: Identifiable, Equatable {
    public let id: String
    public let name: String
    /// What its marker says: initials.
    public let label: String
    public let latitude: Double
    public let longitude: Double
    /// A zone's radius, or how far off an entity's position may be, in metres.
    public let radius: Double?
    public let isZone: Bool
    public let isPassive: Bool
    public let color: Color
    /// A zone's icon, drawn on its marker instead of its initials.
    public let icon: MaterialDesignIcons?
    /// Whether a zone's radius is drawn: the map dashboard draws it only on its Zones tab and for
    /// the zone selected.
    public let showsRadius: Bool

    public init(
        id: String,
        name: String,
        label: String,
        latitude: Double,
        longitude: Double,
        radius: Double? = nil,
        isZone: Bool = false,
        isPassive: Bool = false,
        color: Color = .haPrimary,
        icon: MaterialDesignIcons? = nil,
        showsRadius: Bool = true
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
        self.icon = icon
        self.showsRadius = showsRadius
    }

    /// What a fit of the map depends on: which place it is and where.
    var fitKey: String {
        "\(id)|\(latitude)|\(longitude)"
    }
}
#endif
