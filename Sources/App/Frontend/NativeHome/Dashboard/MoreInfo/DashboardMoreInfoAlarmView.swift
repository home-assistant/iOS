import HAKit
import Shared
import SwiftUI

/// The details of an alarm: its state over the modes it can be put in. The app's side of the
/// frontend's `more-info-alarm_control_panel`.
///
/// Where the frontend opens its keypad for an alarm that asks for a code, this asks for it in an
/// alert of the system's.
struct DashboardMoreInfoAlarmView: View {
    @EnvironmentObject private var context: DashboardContext
    /// The mode waiting for the code to be typed.
    @State private var pendingService: String?
    @State private var code = ""

    let entity: HAEntity
    let now: Date

    /// One mode of an alarm: the frontend's `ALARM_MODES`, in the order its dialog shows them.
    private struct Mode {
        let state: String
        let service: String
        let icon: MaterialDesignIcons
        /// The bit of `AlarmControlPanelEntityFeature` the mode needs. Disarming needs none.
        let feature: Int?
    }

    private static let modes: [Mode] = [
        Mode(state: "armed_home", service: "alarm_arm_home", icon: .shieldHomeIcon, feature: 1),
        Mode(state: "armed_away", service: "alarm_arm_away", icon: .shieldLockIcon, feature: 2),
        Mode(state: "armed_night", service: "alarm_arm_night", icon: .shieldMoonIcon, feature: 4),
        Mode(state: "armed_vacation", service: "alarm_arm_vacation", icon: .shieldAirplaneIcon, feature: 32),
        Mode(state: "armed_custom_bypass", service: "alarm_arm_custom_bypass", icon: .shieldIcon, feature: 16),
        Mode(state: "disarmed", service: "alarm_disarm", icon: .shieldOffIcon, feature: nil),
    ]
    /// How tall one mode is on the control, which is as tall as it has modes.
    private static let modeHeight: CGFloat = 64

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let codeFormat = attributes.string("code_format")
        let hasCode = codeFormat?.isEmpty == false
        // Disarming always takes the code; arming only when the alarm says so.
        let needsCodeToArm = hasCode && attributes.bool("code_arm_required") != false
        let modes = Self.modes.filter { mode in
            mode.feature.map(attributes.supports) ?? true
        }
        let send: (String, String?) -> Void = { service, code in
            context.callService(
                domain: "alarm_control_panel",
                service: service,
                entityId: entity.entityId,
                data: code.map { ["code": .string($0)] } ?? [:]
            )
        }
        HAMoreInfoLayout {
            HAMoreInfoStateHeader(
                state: context.presenter.stateText(entity),
                lastChanged: entity.lastChanged,
                now: now
            )
        } controls: {
            HAControlSelect(
                options: modes.map { mode in
                    HAControlSelectOption(
                        id: mode.state,
                        label: Domain.alarmControlPanel.localizedState(for: mode.state).leadingCapitalized,
                        icon: mode.icon
                    )
                },
                selection: Binding(
                    get: { entity.state },
                    set: { selected in
                        guard let mode = modes.first(where: { $0.state == selected }), mode.state != entity.state else {
                            return
                        }
                        if mode.state == "disarmed" ? hasCode : needsCodeToArm {
                            code = ""
                            pendingService = mode.service
                        } else {
                            send(mode.service, nil)
                        }
                    }
                ),
                vertical: true,
                isDisabled: entity.state == "unavailable",
                tint: context.presenter.color(entity: entity),
                thickness: DesignSystem.StateControl.dialDiameter * 0.6
            )
            .frame(height: Self.modeHeight * CGFloat(modes.count))
        }
        .alert(
            L10n.NativeHome.MoreInfo.Alarm.enterCode,
            isPresented: Binding(get: { pendingService != nil }, set: { isPresented in
                if !isPresented {
                    pendingService = nil
                }
            })
        ) {
            SecureField(L10n.NativeHome.MoreInfo.Alarm.code, text: $code)
                .keyboardType(codeFormat == "number" ? .numberPad : .default)
            Button(L10n.cancelLabel, role: .cancel) {
                code = ""
            }
            Button(L10n.okLabel) {
                if let pendingService {
                    send(pendingService, code)
                }
                code = ""
            }
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("alarm_control_panel.home") {
        DashboardMoreInfoAlarmView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
