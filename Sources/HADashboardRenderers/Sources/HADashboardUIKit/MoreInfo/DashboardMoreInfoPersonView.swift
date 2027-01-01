import HAKit
import SwiftUI

/// A person's details below their history: the frontend's `more-info-person`. A map of where they
/// say they are and, for an administrator, "Create zone" where they are in none, which opens the
/// new zone's editor by its address.
struct DashboardMoreInfoPersonView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity

    var body: some View {
        let states = Dictionary(context.states.all.map { ($0.entityId, $0) }, uniquingKeysWith: { first, _ in first })
        // On the map where they say they are, or in the zone they are in.
        let place = MapRules.place(of: entity, presenter: context.presenter, states: states)
        // A zone is made of their own coordinates, by someone who may make one.
        let hasOwnLocation = entity.attributes.dictionary["latitude"] is NSNumber
            && entity.attributes.dictionary["longitude"] is NSNumber
        let canCreateZone = hasOwnLocation && context.hass.user?.isAdmin == true
        if #available(iOS 17.0, *), place != nil || canCreateZone {
            HAMoreInfoPerson(
                places: place.map { place in
                    [HAMapPlace(
                        id: place.entityId,
                        name: place.name,
                        label: place.label,
                        latitude: place.latitude,
                        longitude: place.longitude,
                        radius: place.radius,
                        color: Self.color(place.color)
                    )]
                } ?? [],
                actions: canCreateZone ? [HAMoreInfoAction(id: "create_zone", title: context.strings.createZone) {
                    // The zone editor's own page, on where the person is.
                    context.perform(.navigate(path: PersonZoneLink.newZoneAddress(of: entity.attributes.dictionary)))
                }] : []
            )
        }
    }

    private static func color(_ color: MapPlace.Color) -> Color {
        switch color {
        case .primary: .haPrimary
        case .secondaryText: Color(uiColor: .secondaryLabel)
        case let .palette(index): FrontendColors(rawValue: "--color-\(index)")?.color ?? .haPrimary
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.all.first(where: { $0.domain == "person" }) {
        DashboardMoreInfoPersonView(entity: entity)
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
