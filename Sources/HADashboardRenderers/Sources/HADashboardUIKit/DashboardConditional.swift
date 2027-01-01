import SwiftUI

/// Shows its content only while a list of visibility conditions holds.
///
/// Conditions read live states, so this observes the state store. Content with no conditions
/// should not be wrapped in it, so that it does not observe states it never reads.
struct DashboardConditional<Content: View>: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardViewColumns) private var viewColumns
    @ObservedObject private var states: DashboardStateStore

    private let conditions: [HADashboardCondition]
    private let content: Content

    init(conditions: [HADashboardCondition], states: DashboardStateStore, @ViewBuilder content: () -> Content) {
        self.conditions = conditions
        self.states = states
        self.content = content()
    }

    var body: some View {
        if conditions.dependOnTime {
            // The time passing is a change no state reports: the conditions are checked again
            // every minute, which is how fine a `time` condition is worth following.
            TimelineView(.everyMinute) { timeline in
                if conditions.areMet(in: context.conditionContext(viewColumns: viewColumns, now: timeline.date)) {
                    content
                        .transition(.haGrow)
                }
            }
        } else if conditions.areMet(in: context.conditionContext(viewColumns: viewColumns)) {
            content
                .transition(.haGrow)
        }
    }
}

#Preview {
    VStack {
        DashboardConditional(
            conditions: [.state(entity: "light.ceiling", attribute: nil, state: ["on"], stateNot: nil)],
            states: DashboardPreviewFixtures.context.states
        ) {
            Text(verbatim: "Shown while the ceiling light is on")
        }
        DashboardConditional(
            conditions: [.state(entity: "light.ceiling", attribute: nil, state: ["off"], stateNot: nil)],
            states: DashboardPreviewFixtures.context.states
        ) {
            Text(verbatim: "Hidden while the ceiling light is on")
        }
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
