import HAKit
import SwiftUI

/// The switch at the end of an entity's row (`hui-toggle-entity-row`): the frontend's small
/// switch, or its two buttons for an entity that cannot say which state it is in.
public struct DashboardEntityRowToggle: View {
    private let entity: HAEntity

    /// `nil` for an entity whose row reads its state instead, and for one that is not available.
    public init?(entity: HAEntity?) {
        guard let entity, entity.state != "unavailable",
              Domain(rawValue: DashboardEntityState.domain(of: entity.entityId))?.hasToggleRow == true else {
            return nil
        }
        self.entity = entity
    }

    public var body: some View {
        DashboardEntityToggle(
            entity: entity,
            toggle: StateCardToggle(
                isOn: entity.state == "on",
                isAssumed: entity.attributes.dictionary["assumed_state"] as? Bool == true,
                isStateKnown: EntityActivityState(rawValue: entity.state) != .unknown
            )
        )
    }
}

#Preview {
    DashboardEntityRowToggle(entity: DashboardPreviewFixtures.context.states.entity("light.ceiling"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
