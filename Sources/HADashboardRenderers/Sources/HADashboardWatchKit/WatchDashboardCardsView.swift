#if os(watchOS)
import HADashboardKit
import SwiftUI

/// A list of cards on the grid.
struct WatchDashboardCardsView: View {
    @EnvironmentObject private var context: DashboardContext
    let cards: [HADashboardCard]

    var body: some View {
        WatchDashboardGrid {
            ForEach(cards.filter { !$0.isDisabled && $0.isOnWatch }) { card in
                Group {
                    if card.visibility.isEmpty {
                        WatchDashboardCardView(card: card)
                    } else {
                        WatchDashboardConditional(conditions: card.visibility, states: context.states) {
                            WatchDashboardCardView(card: card)
                        }
                    }
                }
                .layoutValue(key: WatchDashboardGrid.Span.self, value: card.watchColumns)
            }
        }
    }
}

#Preview {
    ScrollView {
        WatchDashboardCardsView(cards: WatchDashboardPreviewFixtures.view.sections[0].cards)
    }
    .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
