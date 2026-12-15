import HAKit
import Shared
import SwiftUI

/// The details of something that is only on or off (a switch, a helper, a siren): its state over
/// one large switch. The app's side of the frontend's `more-info-toggle`.
struct DashboardMoreInfoToggleView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date

    var body: some View {
        let isUnavailable = entity.state == "unavailable"
        HAMoreInfoLayout {
            HAMoreInfoStateHeader(
                state: context.presenter.stateText(entity),
                lastChanged: entity.lastChanged,
                now: now
            )
        } controls: {
            HAStateControlToggle(
                isOn: Binding(
                    get: { entity.state == "on" },
                    set: { isOn in
                        // The generic action turns on or off whatever the entity's domain is.
                        context.callService(
                            domain: "homeassistant",
                            service: isOn ? "turn_on" : "turn_off",
                            entityId: entity.entityId
                        )
                    }
                ),
                onColor: context.presenter.color(entity: entity),
                isAssumedState: DashboardEntityAttributes(entity).bool("assumed_state") == true,
                isDisabled: isUnavailable
            )
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("switch.coffee_machine") {
        DashboardMoreInfoToggleView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
