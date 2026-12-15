import Shared
import SwiftUI

/// The `toggle` feature: a switch as wide as the card, for anything that turns on and off.
struct DashboardToggleFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        let state = entity.entity
        HAControlSwitch(
            isOn: Binding(
                get: { context.presenter.isActive(state) },
                set: { isOn in
                    // The generic action turns on or off whatever the entity's domain is.
                    context.callService(
                        domain: "homeassistant",
                        service: isOn ? "turn_on" : "turn_off",
                        entityId: entity.entityId
                    )
                }
            ),
            iconOn: .powerIcon,
            iconOff: .powerOffIcon,
            isDisabled: state == nil || state?.state == "unavailable",
            label: HADesignSystemEnvironment.current.strings.turnOn,
            onColor: context.presenter.color(entity: state)
        )
    }
}

#Preview {
    DashboardToggleFeatureView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "switch.coffee_machine")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
