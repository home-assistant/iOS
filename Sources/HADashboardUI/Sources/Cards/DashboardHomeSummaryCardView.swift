import SwiftUI

/// One of the home dashboard's summaries: the app's side of the frontend's
/// `hui-home-summary-card`, a tile that counts across the home ("2 on", "All secure").
struct DashboardHomeSummaryCardView: View {
    @EnvironmentObject private var context: DashboardContext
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
        let color = DashboardColor.color(named: card.summary.color) ?? .haPrimary
        HATileCard(
            icon: MaterialDesignIcons(serversideValueNamed: card.summary.icon, fallback: .helpCircleOutlineIcon),
            color: color,
            primary: context.strings.home.label(for: card.summary),
            secondary: context.strings.summaryText(status),
            vertical: card.isVertical,
            isActive: true,
            onTap: { context.run(card.tapAction) },
            showsIconBackground: false
        )
        .haHoldAction(context.hold(card.holdAction))
        // Active alerts tint the whole card, not only its icon.
        .overlay {
            if card.summary == .alerts {
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf)
                    .fill(color.opacity(0.3))
                    .allowsHitTesting(false)
            }
        }
    }
}

#Preview {
    VStack {
        ForEach(["light", "climate", "security", "media_players", "maintenance"], id: \.self) { summary in
            DashboardHomeSummaryCardView(
                card: DashboardPreviewFixtures.homeSummary(summary),
                states: DashboardPreviewFixtures.context.states
            )
        }
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
