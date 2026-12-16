import Shared
import SwiftUI

/// The `alert` card: an entity that needs attention, as a tile in the colour of how badly.
struct DashboardAlertCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let card: HADashboardAlertCard

    init(card: HADashboardAlertCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        HATileCard(
            icon: presenter.icon(entityId: card.entity, entity: state),
            color: DashboardColor.color(named: card.alertColor) ?? FrontendColors.errorColor.color,
            primary: presenter.name(entityId: card.entity, entity: state),
            secondary: presenter.text(
                nil,
                defaultParts: [.state(variant: nil), .name(.area)],
                entityId: card.entity,
                entity: state
            ),
            isActive: true,
            onTap: { context.run(.moreInfo(entityId: card.entity)) }
        )
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(
        yaml: "type: alert\nentity: lock.front_door\nalert_color: red"
    ))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
