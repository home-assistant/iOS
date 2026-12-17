import HAKit
import SwiftUI

/// The row at the top of the details of an entity with nothing to control: its icon and name,
/// when it last changed, and what it reads. The app's side of the frontend's
/// `state-card-display`.
struct DashboardMoreInfoStateView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date

    var body: some View {
        let presenter = context.presenter
        HAMoreInfoStateCard(
            name: presenter.name(entityId: entity.entityId, entity: entity),
            icon: presenter.icon(entityId: entity.entityId, entity: entity),
            color: presenter.color(entity: entity),
            lastChanged: entity.lastChanged,
            now: now
        ) {
            Text(presenter.stateText(entity))
                .foregroundStyle(Color(uiColor: .label))
                .multilineTextAlignment(.trailing)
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
