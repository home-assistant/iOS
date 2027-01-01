import SwiftUI

/// One column of a view that flows its cards: they keep their own heights, one under the other.
///
/// A card its conditions hide leaves no gap.
struct DashboardCardColumn: View {
    @EnvironmentObject private var context: DashboardContext

    let cards: [DashboardReorderableCard]
    var spacing: CGFloat = DesignSystem.Spaces.one
    /// Which of the view's collections the cards are. `nil` when they stay where they are.
    var collection: DashboardCardCollection?
    /// Moves the view's cards. `nil` where they stay.
    var drag: DashboardCardDrag?

    init(
        cards: [DashboardReorderableCard],
        spacing: CGFloat = DesignSystem.Spaces.one,
        collection: DashboardCardCollection? = nil,
        drag: DashboardCardDrag? = nil
    ) {
        self.cards = cards
        self.spacing = spacing
        self.collection = collection
        self.drag = drag
    }

    /// Cards that stay where they are.
    init(cards: [HADashboardCard], spacing: CGFloat = DesignSystem.Spaces.one) {
        self.init(cards: cards.map { DashboardReorderableCard($0, scope: "card") }, spacing: spacing)
    }

    var body: some View {
        VStack(spacing: spacing) {
            ForEach(cards) { item in
                if item.card.visibility.isEmpty {
                    drawn(item)
                } else {
                    DashboardConditional(conditions: item.card.visibility, states: context.states) {
                        drawn(item)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func drawn(_ item: DashboardReorderableCard) -> some View {
        DashboardCardView(card: item.card)
            .dashboardTapSource(id: item.id)
            .dashboardCardDrag(item, in: collection?.list, drag: drag)
    }
}

#Preview {
    DashboardCardColumn(cards: [
        DashboardPreviewFixtures.card(yaml: "type: tile\nentity: light.ceiling"),
        DashboardPreviewFixtures.card(yaml: "type: entity\nentity: sensor.temperature"),
    ])
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
