import HAKit
import SwiftUI

/// An alarm panel card: the alarm's name and state, a button for each mode it can be set to, and a
/// field for the code when the alarm asks for one, with a keypad when it is digits. The app's side of the frontend's
/// `hui-alarm-panel-card`.
struct DashboardAlarmPanelCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let card: HADashboardAlarmPanelCard
    @State private var code = ""
    @State private var defaultCode: String?

    init(card: HADashboardAlarmPanelCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity {
            let presenter = context.presenter
            let rules = AlarmPanelRules(entity: state, states: card.states, defaultCode: defaultCode)
            HAAlarmPanelCard(
                name: presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
                    ?? presenter.name(entityId: card.entity, entity: state),
                state: presenter.stateText(state),
                stateColor: state.state == AlarmMode.disarmed.rawValue ? .haDisabled : presenter.color(entity: state),
                icon: presenter.icon(entityId: card.entity, entity: state),
                modes: rules.modes.map { mode in
                    HAControlSelectOption(
                        id: Self.optionId(of: mode),
                        label: mode.actionLabel(context.strings),
                        icon: mode.icon
                    )
                },
                code: $code,
                codeEntry: !rules.asksForCode ? .none : rules.showsKeypad ? .number : .text,
                codeLabel: context.strings.alarmCode,
                pulses: rules.isChanging,
                onState: { context.run(.moreInfo(entityId: card.entity)) }
            ) { option in
                guard let mode = AlarmMode.allCases.first(where: { Self.optionId(of: $0) == option.id }) else {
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
            .task(id: card.entity) {
                defaultCode = await AlarmPanelRules.defaultCode(inSettings: context.loadEntitySettings(card.entity))
            }
        } else {
            HAMessageCard(header: card.entity, message: context.strings.entityNotFound)
        }
    }

    /// Disarming has an id of its own: the card draws that button as the dangerous one.
    private static func optionId(of mode: AlarmMode) -> String {
        mode == .disarmed ? HAAlarmPanelCard.disarmId : mode.rawValue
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
