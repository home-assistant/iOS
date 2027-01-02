import HAKit
import SwiftUI

/// The details of an alarm: its state over the modes it can be put in, or, while it is going off
/// or about to, its icon pulsing over a button that disarms it. The app's side of the frontend's
/// `more-info-alarm_control_panel`.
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
        let header = HAMoreInfoStateHeader(
            state: context.presenter.stateText(entity),
            lastChanged: entity.lastChanged,
            now: now
        )
        Group {
            if AlarmTransitionState.contains(entity.state) {
                HAMoreInfoLayout {
                    header
                } controls: {
                    HAMoreInfoAlarmStatus(
                        icon: context.presenter.icon(entityId: entity.entityId, entity: entity),
                        color: context.presenter.color(entity: entity),
                        label: context.presenter.stateText(entity)
                    )
                } footer: {
                    // `ha-control-button.disarm { height: 60px; min-width: 130px; max-width: 200px }`.
                    HAControlButton(
                        title: context.strings.alarmDisarm,
                        cornerRadius: DesignSystem.CornerRadius.three
                    ) {
                        if hasCode {
                            code = ""
                            pendingService = AlarmMode.disarmed.service
                        } else {
                            send(AlarmMode.disarmed.service, nil)
                        }
                    }
                    .frame(minWidth: 130, maxWidth: 200)
                    .frame(height: 60)
                }
            } else {
                HAMoreInfoLayout {
                    header
                } controls: {
                    modeSelect(modes: modes, hasCode: hasCode, needsCodeToArm: needsCodeToArm, send: send)
                }
            }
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

    /// The modes the alarm can be put in, one above the other:
    /// `ha-state-control-alarm_control_panel-modes`.
    private func modeSelect(
        modes: [AlarmMode],
        hasCode: Bool,
        needsCodeToArm: Bool,
        send: @escaping (Service, String?) -> Void
    ) -> some View {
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
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("alarm_control_panel.home") {
        DashboardMoreInfoAlarmView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
