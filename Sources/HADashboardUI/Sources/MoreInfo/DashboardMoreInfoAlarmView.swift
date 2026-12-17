import HAKit
import SwiftUI

/// The details of an alarm: its state over the modes it can be put in. The app's side of the
/// frontend's `more-info-alarm_control_panel`.
///
/// Where the frontend opens its keypad for an alarm that asks for a code, this asks for it in an
/// alert of the system's.
struct DashboardMoreInfoAlarmView: View {
    @EnvironmentObject private var context: DashboardContext
    /// The mode waiting for the code to be typed.
    @State private var pendingService: Service?
    @State private var code = ""

    let entity: HAEntity
    let now: Date

    /// `max(320px, modes * 80px)`: each mode gets 80pt of the control's height.
    private static let modeHeight: CGFloat = 80

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let codeFormat = attributes.string("code_format")
        let hasCode = codeFormat?.isEmpty == false
        // Disarming always takes the code; arming only when the alarm says so.
        let needsCodeToArm = hasCode && attributes.bool("code_arm_required") != false
        let modes = AlarmMode.supported(by: attributes.supportedFeatures, in: AlarmMode.detailsOrder)
        let send: (Service, String?) -> Void = { service, code in
            context.callService(
                domain: .alarmControlPanel,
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
                        id: mode.rawValue,
                        label: mode.label(context.strings),
                        icon: mode.icon
                    )
                },
                selection: Binding(
                    get: { entity.state },
                    set: { selected in
                        guard let mode = modes.first(where: { $0.rawValue == selected }),
                              mode.rawValue != entity.state else {
                            return
                        }
                        if mode == .disarmed ? hasCode : needsCodeToArm {
                            code = ""
                            pendingService = mode.service
                        } else {
                            send(mode.service, nil)
                        }
                    }
                ),
                vertical: true,
                isDisabled: entity.state == Domain.State.unavailable.rawValue,
                tint: context.presenter.color(entity: entity),
                thickness: DesignSystem.StateControl.thickness,
                cornerRadius: DesignSystem.StateControl.cornerRadius
            )
            .frame(height: max(DesignSystem.StateControl.length, Self.modeHeight * CGFloat(modes.count)))
        }
        .alert(
            context.strings.alarmEnterCode,
            isPresented: Binding(get: { pendingService != nil }, set: { isPresented in
                if !isPresented {
                    pendingService = nil
                }
            })
        ) {
            SecureField(context.strings.alarmCode, text: $code)
                .keyboardType(codeFormat == "number" ? .numberPad : .default)
            Button(context.strings.cancel, role: .cancel) {
                code = ""
            }
            Button(context.strings.ok) {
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
