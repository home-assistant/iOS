#if os(tvOS)
import CoreLocation
import SwiftUI

/// A place on a map, with what it is drawn with.
struct TVMapPlace: Identifiable, Equatable {
    let id: String
    let name: String
    let label: String
    let coordinate: CLLocationCoordinate2D
    let radius: Double?
    let isZone: Bool
    let color: Color
    let icon: MaterialDesignIcons?

    static func == (lhs: TVMapPlace, rhs: TVMapPlace) -> Bool {
        lhs.id == rhs.id && lhs.name == rhs.name && lhs.label == rhs.label && lhs.radius == rhs.radius
            && lhs.coordinate.latitude == rhs.coordinate.latitude
            && lhs.coordinate.longitude == rhs.coordinate.longitude && lhs.color == rhs.color
            && lhs.isZone == rhs.isZone && lhs.icon == rhs.icon
    }

    init(_ place: MapPlace, card: HADashboardMapCard, theme: ResolvedTheme) {
        self.id = place.entityId
        self.name = place.name
        self.label = place.label
        self.coordinate = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
        self.radius = place.radius
        self.isZone = place.kind == .zone
        self.icon = place.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .mapMarkerRadiusIcon) }
        let configured = card.entities.first { $0.entity == place.entityId }?.color
        self.color = theme.color(named: configured) ?? {
            switch place.color {
            case .primary: theme.color(.primary)
            case .secondaryText: theme.color(.secondaryText)
            case let .palette(index): theme.graphColor(index - 1)
            }
        }()
    }

    /// People and things first, which is who a map is looked at for, then the zones.
    static func listed(_ places: [TVMapPlace]) -> [TVMapPlace] {
        places.filter { !$0.isZone } + places.filter(\.isZone)
    }
}
#endif
