import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Whether the conditions of a card's visibility hold right now (`ha-visibility-status`).
struct DashboardConfigVisibilityStatus: View {
    @EnvironmentObject private var context: DashboardContext
    let conditions: [HADashboardValue]
    let entityId: String?
    @ObservedObject var states: DashboardStateStore

    var body: some View {
        let words = context.strings.form.words
        // The time passing is a change no state reports.
        TimelineView(.everyMinute) { timeline in
            let state = DashboardConditionState(
                all: conditions,
                in: context.conditionContext(viewColumns: nil, entityId: entityId, now: timeline.date)
            )
            let key = "condition-editor.visibility_status.\(name(state))"
            HAAlertView(title: words.text("\(key).headline"), alertType: type(state), icon: icon(state)) {
                Text(words.text(conditions.isEmpty ? "\(key).supporting_empty" : "\(key).supporting"))
            }
        }
    }

    private func name(_ state: DashboardConditionState) -> String {
        switch state {
        case .pass: "visible"
        case .fail: "hidden"
        case .unknown: "unknown"
        case .invalid: "invalid"
        }
    }

    private func type(_ state: DashboardConditionState) -> HAAlertType {
        switch state {
        case .pass: .success
        case .fail: .warning
        case .unknown: .info
        case .invalid: .error
        }
    }

    private func icon(_ state: DashboardConditionState) -> MaterialDesignIcons {
        switch state {
        case .pass: .eyeIcon
        case .fail: .eyeOffIcon
        case .unknown: .helpCircleIcon
        case .invalid: .alertCircleIcon
        }
    }
}

#Preview {
    DashboardConfigVisibilityStatus(
        conditions: [],
        entityId: nil,
        states: DashboardPanelsPreviewFixtures.context.states
    )
    .padding()
    .environmentObject(DashboardPanelsPreviewFixtures.context)
}
