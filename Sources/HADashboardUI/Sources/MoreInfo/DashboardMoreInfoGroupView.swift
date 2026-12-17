import HAKit
import SwiftUI

/// A group's details: the details of the kind of entity it is made of, working all of them at
/// once, or its own row where its members are of several kinds; then each member on a row of its
/// own. The app's side of the frontend's `more-info-group`.
struct DashboardMoreInfoGroupView<Controls: View>: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date
    /// The details of an entity of the members' kind.
    @ViewBuilder let controls: (HAEntity) -> Controls

    var body: some View {
        let members = GroupRules.memberIds(of: entity).compactMap(context.states.entity)
        // `state-card-content { margin-top: var(--ha-space-2) }` on each member, under the
        // group's own row and its `margin-bottom: var(--ha-space-4)` where it has one.
        VStack(spacing: DesignSystem.Spaces.one) {
            if let asMember = GroupRules.entityAsMemberDomain(entity, members: members) {
                controls(asMember)
            } else {
                DashboardMoreInfoStateView(entity: entity, now: now)
                    .padding(.bottom, DesignSystem.Spaces.two)
            }
            ForEach(members, id: \.entityId) { member in
                HAMoreInfoStateCard(
                    name: context.presenter.name(entityId: member.entityId, entity: member),
                    icon: context.presenter.icon(entityId: member.entityId, entity: member),
                    color: context.presenter.badgeColor(entity: member)
                ) {
                    if let toggle = StateCardToggle(entity: member, member: context.states.entity) {
                        DashboardEntityToggle(entity: member, toggle: toggle)
                    } else {
                        Text(context.presenter.stateText(member))
                            .foregroundStyle(Color(uiColor: .label))
                            .multilineTextAlignment(.trailing)
                    }
                }
            }
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("group.downstairs", "on", [
        "friendly_name": "Downstairs", "entity_id": ["light.ceiling", "light.kitchen"],
    ]) {
        DashboardMoreInfoGroupView(entity: entity, now: Date()) { _ in EmptyView() }
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
