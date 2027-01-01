#if os(watchOS)
import SwiftUI

/// Shows its content only while one of several lists of visibility conditions holds.
///
/// Conditions read live states, so this observes the state store. Content with no conditions is not
/// wrapped in it, so that it does not observe states it never reads.
struct WatchDashboardConditional<Content: View>: View {
    @EnvironmentObject private var context: DashboardContext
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

    init(conditions: [HADashboardCondition], states: DashboardStateStore, @ViewBuilder content: () -> Content) {
        self.init(anyOf: [conditions], states: states, content: content)
    }

    var body: some View {
        if alternatives.contains(where: \.dependOnTime) {
            // The time passing is a change no state reports: checked again every minute.
            TimelineView(.everyMinute) { timeline in
                if isMet(now: timeline.date) {
                    content
                }
            }
        } else if isMet(now: Date()) {
            content
        }
    }

    private func isMet(now: Date) -> Bool {
        let conditions = context.conditionContext(viewColumns: WatchDashboardMetrics.viewColumns, now: now)
        return alternatives.contains { $0.areMet(in: conditions) }
    }
}

#Preview {
    WatchDashboardConditional(
        conditions: [.state(entity: "light.ceiling", attribute: nil, state: ["on"], stateNot: nil)],
        states: WatchDashboardPreviewFixtures.context.states
    ) {
        Text(verbatim: "Shown while the ceiling light is on")
    }
    .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
