import Shared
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

    /// One mode of an alarm: the frontend's `ALARM_MODES`, in the order the feature shows them.
    private struct Mode {
        let state: String
        let service: String
        let icon: MaterialDesignIcons
        /// The bit of `AlarmControlPanelEntityFeature` the mode needs. Disarming needs none.
        let feature: Int?
    }

    private static let modes: [Mode] = [
        Mode(state: "disarmed", service: "alarm_disarm", icon: .shieldOffIcon, feature: nil),
        Mode(state: "armed_custom_bypass", service: "alarm_arm_custom_bypass", icon: .shieldIcon, feature: 16),
        Mode(state: "armed_vacation", service: "alarm_arm_vacation", icon: .airplaneIcon, feature: 32),
        Mode(state: "armed_night", service: "alarm_arm_night", icon: .moonWaningCrescentIcon, feature: 4),
        Mode(state: "armed_away", service: "alarm_arm_away", icon: .lockIcon, feature: 2),
        Mode(state: "armed_home", service: "alarm_arm_home", icon: .homeIcon, feature: 1),
    ]

    var body: some View {
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        let features = (attributes["supported_features"] as? NSNumber)?.intValue ?? 0
        let hasCode = (attributes["code_format"] as? String)?.isEmpty == false
        let needsCodeToArm = hasCode && attributes["code_arm_required"] as? Bool != false
        let modes = Self.modes.filter { mode in
            mode.feature.map { features & $0 != 0 } ?? true
        }
        func select(_ mode: Mode) {
            if mode.state == "disarmed" ? hasCode : needsCodeToArm {
                context.perform(.moreInfo(entityId: entity.entityId))
            } else {
                context.callService(domain: "alarm_control_panel", service: mode.service, entityId: entity.entityId)
            }
        }
        return Group {
            if ["triggered", "arming", "pending"].contains(state?.state) {
                // Mid-way into a mode, the only thing left to do is to disarm.
                HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
                    HAControlButton(
                        icon: .shieldOffIcon,
                        label: Domain.alarmControlPanel.localizedState(for: "disarmed"),
                        size: nil
                    ) {
                        if let disarm = Self.modes.first {
                            select(disarm)
                        }
                    }
                }
            } else {
                HAControlSelect(
                    options: modes.map { mode in
                        HAControlSelectOption(
                            id: mode.state,
                            label: Domain.alarmControlPanel.localizedState(for: mode.state),
                            icon: mode.icon
                        )
                    },
                    selection: Binding(
                        get: { state?.state },
                        set: { selected in
                            if let mode = modes.first(where: { $0.state == selected }) {
                                select(mode)
                            }
                        }
                    ),
                    hidesOptionLabels: true,
                    isDisabled: state == nil || state?.state == "unavailable",
                    tint: context.presenter.color(entity: state),
                    thickness: DashboardCardFeaturesView.height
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
