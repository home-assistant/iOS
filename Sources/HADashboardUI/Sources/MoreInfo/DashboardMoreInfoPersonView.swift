import HAKit
import SwiftUI

/// A person's details below their history: the frontend's `more-info-person`. A map of where they
/// say they are and, for an administrator, "Create zone" where they are in none, which has no
/// native version yet.
struct DashboardMoreInfoPersonView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity

    var body: some View {
        let place = MapRules.place(of: entity, presenter: context.presenter)
        // A zone is made of a place, by someone who may make one, for a person away from them all.
        let canCreateZone = place != nil && context.hass.user?.isAdmin == true
            && entity.state == PresenceState.notHome.rawValue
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
                        color: FrontendColors.color1.color
                    )]
                } ?? [],
                actions: canCreateZone ? [HAMoreInfoAction(id: "create_zone", title: context.strings.createZone) {
                    context.perform(.unavailable(.createZone))
                }] : []
            )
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
