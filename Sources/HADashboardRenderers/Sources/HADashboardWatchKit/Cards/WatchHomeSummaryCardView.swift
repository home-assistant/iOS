#if os(watchOS)
import HADashboardKit
import HAIconicKit
import SwiftUI

/// One of the home dashboard's summaries, which counts across the home: "2 on", "All secure".
///
/// One whose page is not on the watch still says how things are, and is left out when it has nothing
/// to say either.
struct WatchHomeSummaryCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.watchDashboardNavigation) private var navigation
    /// A summary reads many entities, so it follows the store rather than any one of them.
    @ObservedObject private var states: DashboardStateStore
    private let card: HADashboardHomeSummaryCard

    init(card: HADashboardHomeSummaryCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        let snapshot = states.snapshot
        let status = context.strings.summaryText(context.summaries.status(of: card) { snapshot[$0]?.state })
        let opens = navigation.isAvailable(card.tapAction)
        if opens || status != nil {
            WatchCompactTile(
                icon: MaterialDesignIcons(serversideValueNamed: card.summary.icon, fallback: .helpCircleOutlineIcon),
                color: theme.color(named: card.summary.color) ?? theme.color(.primary),
                primary: context.strings.home.label(for: card.summary),
                secondary: status,
                staleLabel: status != nil && states.isStale ? context.strings.staleState : nil,
                isHighlighted: card.summary == .alerts,
                onTap: opens ? { context.run(card.tapAction) } : nil
            )
            .updatesSummary(card)
        }
    }
}

#Preview {
    WatchHomeSummaryCardView(
        card: HADashboardHomeSummaryCard(value: ["summary": "light", "tap_action": ["action": "toggle"]]),
        states: WatchDashboardPreviewFixtures.context.states
    )
    .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
