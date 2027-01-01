import SwiftUI

/// The `map` card: the entities it lists, with `show_all` everyone and every zone, and the
/// `geo_location` entities of its sources, on a map under its title, as the map dashboard draws
/// them (``MapRules``, ``HAMap``). A tap on a marker opens its entity's details. The frontend's
/// `hui-map-card`.
///
/// Not drawn yet: the paths of `hours_to_show`, marker clustering, a map style, and the
/// `conditions` that filter the entities.
struct DashboardMapCardView: View {
    @EnvironmentObject private var context: DashboardContext
    /// Not observed: the places are worked out again when the states move, and kept as they were
    /// when nothing in them changed, so the map is not drawn again each second states change.
    private let states: DashboardStateStore
    @State private var mapPlaces: [MapPlace] = []

    private let card: HADashboardMapCard

    init(card: HADashboardMapCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        if #available(iOS 17.0, *) {
            HAMapCard(
                title: card.title,
                places: places,
                heightOverWidth: WebFrameAspectRatio.heightOverWidth(card.aspectRatio) ?? 1,
                labels: HAMap.Labels(resetFocus: context.strings.mapResetFocus),
                onSelect: { place in context.run(.moreInfo(entityId: place.id)) }
            )
            // The store says where it is at once, then each time the states have moved.
            .onReceive(states.$revision) { _ in
                refresh()
            }
            .onChange(of: card) { _, _ in
                refresh()
            }
        } else {
            DashboardUnsupportedCardView(type: "map")
        }
    }

    /// Works the places out again from the states, keeping them as they were when nothing in them
    /// changed.
    private func refresh() {
        let places = MapRules.places(for: card, entities: Array(states.all), presenter: context.presenter)
        if places != mapPlaces {
            mapPlaces = places
        }
    }

    private var places: [HAMapPlace] {
        mapPlaces.map { place in
            HAMapPlace(
                id: place.entityId,
                name: place.name,
                label: place.label,
                latitude: place.latitude,
                longitude: place.longitude,
                radius: place.radius,
                isZone: place.kind == .zone,
                isPassive: place.isPassive,
                color: color(place),
                icon: place.icon
                    .map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .mapMarkerRadiusIcon) }
            )
        }
    }

    /// A listed entity's own colour, or the map's.
    private func color(_ place: MapPlace) -> Color {
        if let configured = card.entities.first(where: { $0.entity == place.entityId })?.color,
           let color = DashboardColor.color(named: configured) {
            return color
        }
        return switch place.color {
        case .primary: Color.haPrimary
        case .secondaryText: Color(uiColor: .secondaryLabel)
        case let .palette(index): FrontendColors(rawValue: "--color-\(index)")?.color ?? .haPrimary
        }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: map\ntitle: Home\nshow_all: true"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
