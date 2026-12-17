import HAKit
import SwiftUI

/// The row at the top of the details of an entity with no design of its own: its icon and name,
/// when it last changed, and what it reads, or the switch that turns it on and off. The app's
/// side of the frontend's `state-card-display` and `state-card-toggle`.
struct DashboardMoreInfoStateView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date

    var body: some View {
        let presenter = context.presenter
        HAMoreInfoStateCard(
            name: presenter.name(entityId: entity.entityId, entity: entity),
            icon: presenter.icon(entityId: entity.entityId, entity: entity),
            color: presenter.badgeColor(entity: entity),
            lastChanged: entity.lastChanged,
            now: now
        ) {
            if let toggle = StateCardToggle(entity: entity, member: context.states.entity) {
                DashboardEntityToggle(entity: entity, toggle: toggle)
            } else {
                Text(presenter.stateText(entity))
                    .foregroundStyle(Color(uiColor: .label))
                    .multilineTextAlignment(.trailing)
            }
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("sensor.living_room_temperature") {
        DashboardMoreInfoStateView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
