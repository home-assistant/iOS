import SwiftUI

/// Shows its content while at least one of several lists of visibility conditions holds: a
/// section whose every card is conditional is shown only while one of its cards is, as the
/// frontend hides a section once all its cards are hidden (`hui-section`).
///
/// Conditions read live states, so this observes the state store.
struct DashboardAnyConditional<Content: View>: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardViewColumns) private var viewColumns
    @ObservedObject private var states: DashboardStateStore

    private let alternatives: [[HADashboardCondition]]
    private let content: Content

    init(
        anyOf alternatives: [[HADashboardCondition]],
        states: DashboardStateStore,
        @ViewBuilder content: () -> Content
    ) {
        self.alternatives = alternatives
        self.states = states
        self.content = content()
    }

    var body: some View {
        if alternatives.contains(where: \.dependOnTime) {
            // A `time` condition changes with no state: checked again every minute.
            TimelineView(.everyMinute) { timeline in
                if isAnyMet(now: timeline.date) {
                    content
                        .transition(.haGrow)
                }
            }
        } else if isAnyMet(now: Date()) {
            content
                .transition(.haGrow)
        }
    }

    private func isAnyMet(now: Date) -> Bool {
        let conditions = context.conditionContext(viewColumns: viewColumns, now: now)
        return alternatives.contains { $0.areMet(in: conditions) }
    }
}

#Preview {
    DashboardAnyConditional(
        anyOf: [
            [.state(entity: "light.ceiling", attribute: nil, state: ["off"], stateNot: nil)],
            [.state(entity: "light.ceiling", attribute: nil, state: ["on"], stateNot: nil)],
        ],
        states: DashboardPreviewFixtures.context.states
    ) {
        Text(verbatim: "Shown while either holds")
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
