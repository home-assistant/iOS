import HAKit
import SwiftUI

/// The details of something that is only on or off (a switch, a helper, a siren): its state over
/// one large switch. The app's side of the frontend's `more-info-toggle`.
struct DashboardMoreInfoToggleView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date

    var body: some View {
        let isUnavailable = entity.state == "unavailable"
        // `more-info-switch` and `more-info-input_boolean` draw a power button, `more-info-siren`
        // a speaker; any other keeps the toggle's own lightning.
        let icons: (on: MaterialDesignIcons, off: MaterialDesignIcons) = {
            switch Domain(rawValue: entity.domain) {
            case .switch, .inputBoolean: (.powerIcon, .powerOffIcon)
            case .siren: (.volumeHighIcon, .volumeOffIcon)
            default: (.flashIcon, .flashOffIcon)
            }
        }()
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
                        context.setPower(isOn, entityId: entity.entityId)
                    }
                ),
                onColor: context.presenter.color(entity: entity),
                iconOn: icons.on,
                iconOff: icons.off,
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
