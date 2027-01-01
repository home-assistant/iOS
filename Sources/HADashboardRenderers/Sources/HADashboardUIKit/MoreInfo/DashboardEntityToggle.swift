import HAKit
import SwiftUI

/// The control that turns an entity on and off beside its name, wired to the entity: the app's
/// side of the frontend's `ha-entity-toggle`.
struct DashboardEntityToggle: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let toggle: StateCardToggle

    var body: some View {
        let name = context.presenter.name(entityId: entity.entityId, entity: entity)
        HAEntityToggle(
            isOn: toggle.isOn,
            isAssumed: toggle.isAssumed,
            isStateKnown: toggle.isStateKnown,
            label: context.strings.toggleEntity(name),
            turnOnLabel: context.strings.turnEntityOn(name),
            turnOffLabel: context.strings.turnEntityOff(name)
        ) { isOn in
            HADesignSystemEnvironment.current.playHaptic(.toggle)
            context.setPower(isOn, entityId: entity.entityId)
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("light.ceiling") {
        DashboardEntityToggle(entity: entity, toggle: StateCardToggle(isOn: true))
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
