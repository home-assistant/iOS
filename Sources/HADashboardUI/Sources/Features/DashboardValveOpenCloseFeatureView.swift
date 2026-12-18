import SwiftUI

/// A valve's switch between open and closed: the app's side of the frontend's
/// `hui-valve-open-close-card-feature`.
///
/// A valve that cannot tell where it is gets close, stop and open buttons instead, as the
/// `toggle` feature does, the one for where it is said to be filled with that state's colour.
struct DashboardValveOpenCloseFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, ValveOpenCloseFeature.supports(state) {
            let valve = ValveOpenCloseFeature(state)
            if valve.drawsButtons {
                HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
                    ForEach(valve.buttons(strings: context.strings), id: \.id) { button in
                        let action = CoverAction(rawValue: button.id)
                        HAControlButton(
                            icon: button.icon,
                            label: button.label,
                            isDisabled: button.isDisabled,
                            size: nil,
                            activeColor: action.map(valve.isActive) == true
                                ? context.presenter.color(
                                    entity: state,
                                    inState: (action == .open ? CoverState.open : .closed).rawValue
                                )
                                : nil
                        ) {
                            context.callService(domain: .valve, service: button.service, entityId: state.entityId)
                        }
                    }
                }
            } else {
                HAControlSwitch(
                    isOn: Binding(
                        get: { valve.isOpen },
                        set: { isOpen in
                            context.callService(
                                domain: .valve,
                                service: ValveOpenCloseFeature.service(opening: isOpen),
                                entityId: state.entityId
                            )
                        }
                    ),
                    iconOn: .valveOpenIcon,
                    iconOff: .valveClosedIcon,
                    isDisabled: valve.isUnavailable,
                    label: HADesignSystemEnvironment.current.strings.toggle,
                    onColor: context.presenter.color(entity: state),
                    thickness: DashboardCardFeaturesView.height
                )
            }
        }
    }
}

#Preview {
    VStack {
        DashboardValveOpenCloseFeatureView(
            entity: DashboardEntityObservable(
                entityId: "valve.garden",
                entity: DashboardPreviewFixtures.entity("valve.garden", "open", ["supported_features": 3])
            )
        )
        DashboardValveOpenCloseFeatureView(
            entity: DashboardEntityObservable(
                entityId: "valve.mains",
                entity: DashboardPreviewFixtures.entity("valve.mains", "closed", [
                    "supported_features": 1 | 2 | 8,
                    "assumed_state": true,
                ])
            )
        )
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
