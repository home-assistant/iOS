#if os(tvOS)
import SwiftUI

/// One of the home dashboard's summaries, which counts across the home: "2 on", "All secure".
struct TVHomeSummaryCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    /// A summary reads many entities, so it follows the store rather than any one of them.
    @ObservedObject private var states: DashboardStateStore

    private let card: HADashboardHomeSummaryCard

    init(card: HADashboardHomeSummaryCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        let snapshot = states.snapshot
        let status = context.summaries.status(of: card) { snapshot[$0]?.state }
        TVTile(
            icon: MaterialDesignIcons(serversideValueNamed: card.summary.icon, fallback: .helpCircleOutlineIcon),
            color: theme.color(named: card.summary.color) ?? theme.color(.primary),
            primary: context.strings.home.label(for: card.summary),
            secondary: context.strings.summaryText(status),
            isHighlighted: card.summary == .alerts,
            action: { context.run(card.tapAction) }
        )
    }
}

#Preview {
    TVHomeSummaryCardView(
        card: HADashboardHomeSummaryCard(value: ["summary": "light"]),
        states: TVDashboardPreviewFixtures.context.states
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
