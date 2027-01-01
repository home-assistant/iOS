import HADashboardUIKit
import SwiftUI

/// A row of the automations, scenes or scripts page: the entity's icon and name, when it last
/// ran and where it is, and what the page lets do from the row: an automation's switch, a
/// scene's Activate, a script's Run. It follows its entity by itself, so that an automation that
/// runs redraws its row and not the page.
struct DashboardAutomationRow: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var observed: DashboardEntityObservable
    private let kind: ConfigAutomationKind
    private let listed: AutomationsTableRow

    init(kind: ConfigAutomationKind, row: AutomationsTableRow, states: DashboardStateStore) {
        self.kind = kind
        self.listed = row
        self.observed = states.observable(for: row.entityId)
    }

    private var row: AutomationsTableRow {
        listed.following(observed.entity.map(AutomationsLiveState.init(entity:)), of: kind)
    }

    private func lastRun(_ row: AutomationsTableRow) -> String {
        let label = kind == .scene ? strings.config.lastActivated : strings.config.lastTriggered
        let text = AutomationsLastRun.text(
            row.lastTriggered,
            presenter: context.presenter,
            never: strings.config.never
        )
        return "\(label): \(text)"
    }

    var body: some View {
        let row = row
        DashboardConfigRow(
            title: row.name,
            lines: [lastRun(row), row.areaName].compactMap { $0 },
            isDimmed: !row.isEnabled || row.isUnavailable
        ) {
            DashboardConfigIcon(icon: context.presenter.icon(entityId: row.entityId, entity: observed.entity))
        } trailing: {
            switch kind {
            case .automation:
                Toggle(strings.config.automationEnabled, isOn: Binding(
                    get: { row.isEnabled },
                    set: { context.setPower($0, entityId: row.entityId) }
                ))
                .labelsHidden()
                .disabled(row.isUnavailable)
            case .scene:
                Button(strings.config.activateScene) {
                    context.callService(domain: .scene, service: .turnOn, entityId: row.entityId)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .disabled(row.isUnavailable)
            case .script:
                Button(strings.config.runScript) {
                    context.callService(domain: .script, service: .turnOn, entityId: row.entityId)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .disabled(row.isUnavailable)
            }
        }
        .haThemedFont()
    }
}

#Preview {
    List {
        DashboardAutomationRow(
            kind: .automation,
            row: AutomationsTableRow(
                entityId: "automation.morning_lights",
                name: "Morning lights",
                areaName: "Kitchen"
            ),
            states: DashboardConfigPreviewFixtures.context.states
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
