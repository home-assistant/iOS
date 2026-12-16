import Shared
import SwiftUI

/// The `toggle` feature: a switch as wide as the card, for anything that turns on and off.
///
/// An entity that only assumes its state (it is told what to do and never says what it did) gets
/// two buttons instead, as in the frontend: a switch would claim to know which way it is.
struct DashboardToggleFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        let state = entity.entity
        let isUnavailable = state == nil || state?.state == "unavailable"
        let isOn = context.presenter.isActive(state)
        let color = context.presenter.color(entity: state)
        // The generic action turns on or off whatever the entity's domain is.
        let turn: (Bool) -> Void = { isOn in
            context.callService(
                domain: "homeassistant",
                service: isOn ? "turn_on" : "turn_off",
                entityId: entity.entityId
            )
        }
        if state?.attributes.dictionary["assumed_state"] as? Bool == true || state?.state == "unknown" {
            HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
                HAControlButton(
                    icon: .circleOutlineIcon,
                    label: HADesignSystemEnvironment.current.strings.turnOff,
                    isDisabled: isUnavailable,
                    size: nil,
                    activeColor: state?.state == "off" ? .haDisabled : nil
                ) {
                    turn(false)
                }
                HAControlButton(
                    icon: .powerIcon,
                    label: HADesignSystemEnvironment.current.strings.turnOn,
                    isDisabled: isUnavailable,
                    size: nil,
                    activeColor: isOn ? color : nil
                ) {
                    turn(true)
                }
            }
        } else {
            HAControlSwitch(
                isOn: Binding(get: { isOn }, set: turn),
                iconOn: .powerIcon,
                iconOff: .powerOffIcon,
                isDisabled: isUnavailable,
                label: HADesignSystemEnvironment.current.strings.turnOn,
                onColor: color,
                thickness: DashboardCardFeaturesView.height
            )
        }
    }
}

#Preview {
    DashboardToggleFeatureView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "switch.coffee_machine")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
