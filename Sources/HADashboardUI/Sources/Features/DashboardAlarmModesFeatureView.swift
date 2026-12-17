import SwiftUI

/// An alarm's modes as a row to pick from: the app's side of the frontend's
/// `hui-alarm-modes-card-feature`.
///
/// An alarm that asks for a code is handed to its details, where the code can be typed.
struct DashboardAlarmModesFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        let features = (attributes["supported_features"] as? NSNumber)?.intValue ?? 0
        let hasCode = (attributes["code_format"] as? String)?.isEmpty == false
        let needsCodeToArm = hasCode && attributes["code_arm_required"] as? Bool != false
        let modes = AlarmMode.supported(by: features, in: AlarmMode.featureOrder)
        func select(_ mode: AlarmMode) {
            if mode == .disarmed ? hasCode : needsCodeToArm {
                context.perform(.moreInfo(entityId: entity.entityId))
            } else {
                context.callService(domain: .alarmControlPanel, service: mode.service, entityId: entity.entityId)
            }
        }
        return Group {
            if AlarmTransitionState.contains(state?.state) {
                // Mid-way into a mode, the only thing left to do is to disarm.
                HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
                    HAControlButton(
                        icon: .shieldOffIcon,
                        label: context.presenter.stateName(
                            AlarmMode.disarmed.rawValue,
                            domain: Domain.alarmControlPanel.rawValue
                        ),
                        size: nil
                    ) {
                        select(.disarmed)
                    }
                }
            } else {
                HAControlSelect(
                    options: modes.map { mode in
                        HAControlSelectOption(
                            id: mode.rawValue,
                            label: context.presenter.stateName(
                                mode.rawValue,
                                domain: Domain.alarmControlPanel.rawValue
                            ),
                            icon: mode.icon
                        )
                    },
                    selection: Binding(
                        get: { state?.state },
                        set: { selected in
                            if let mode = modes.first(where: { $0.rawValue == selected }) {
                                select(mode)
                            }
                        }
                    ),
                    hidesOptionLabels: true,
                    isDisabled: state == nil || state?.state == Domain.State.unavailable.rawValue,
                    tint: context.presenter.color(entity: state),
                    thickness: DashboardCardFeaturesView.height,
                    padding: .zero
                )
            }
        }
    }
}

#Preview {
    DashboardAlarmModesFeatureView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "alarm_control_panel.home")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
