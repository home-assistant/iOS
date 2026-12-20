import HAKit
import SwiftUI

/// An alarm panel card: the alarm's name and state, a button for each mode it can be set to, and a
/// keypad for the code when the alarm asks for digits. The app's side of the frontend's
/// `hui-alarm-panel-card`.
struct DashboardAlarmPanelCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let card: HADashboardAlarmPanelCard
    @State private var code = ""

    init(card: HADashboardAlarmPanelCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity {
            let presenter = context.presenter
            let rules = AlarmPanelRules(entity: state, states: card.states)
            HAAlarmPanelCard(
                name: presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
                    ?? presenter.name(entityId: card.entity, entity: state),
                state: presenter.stateText(state),
                stateColor: presenter.color(entity: state),
                modes: rules.modes.map { mode in
                    HAControlSelectOption(id: mode.rawValue, label: mode.label(context.strings), icon: mode.icon)
                },
                code: $code,
                showsKeypad: rules.showsKeypad
            ) { option in
                guard let mode = AlarmMode(rawValue: option.id) else {
                    return
                }
                context.callService(
                    domain: .alarmControlPanel,
                    service: mode.service,
                    entityId: state.entityId,
                    data: AlarmPanelRules.data(code: code)
                )
                code = ""
            }
        } else {
            HAMessageCard(header: card.entity, message: context.strings.entityNotFound)
        }
    }
}

#Preview {
    if let card = HADashboardAlarmPanelCard(value: ["entity": "alarm_control_panel.home"]) {
        DashboardAlarmPanelCardView(
            card: card,
            entity: DashboardPreviewFixtures.context.states.observable(for: "alarm_control_panel.home")
        )
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
