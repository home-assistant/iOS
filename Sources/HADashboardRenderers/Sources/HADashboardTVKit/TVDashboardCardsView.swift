#if os(tvOS)
import SwiftUI

/// A list of cards on the grid.
struct TVDashboardCardsView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.tvShowsCustomCards) private var showsCustomCards
    @Environment(\.tvEnergyCollections) private var energyCollections

    let cards: [HADashboardCard]
    /// Whether they are the one card of a page, which has the whole screen.
    var isPanel = false

    var body: some View {
        TVDashboardGrid {
            ForEach(cards.filter { !$0.isDisabled && $0.isOnTV(showsCustomCards: showsCustomCards) }) { card in
                if card.visibility.isEmpty {
                    cell(card)
                } else {
                    TVDashboardConditional(conditions: card.visibility, states: context.states) {
                        cell(card)
                    }
                }
            }
        }
        // Without it, going down from the end of a short row finds nothing right below and stays.
        .focusSection()
    }

    @ViewBuilder private func cell(_ card: HADashboardCard) -> some View {
        if case let .energy(energy) = card.content, energy.kind == .energySourcesTable, let energyCollections {
            TVEnergyTableCell(collection: energyCollections.collection(
                for: energy.options.collectionKey,
                timeZone: context.presenter.timeZone
            )) { isComparing in
                cell(card, columns: isComparing ? TVDashboardMetrics.columns : card.tvColumns)
            }
        } else {
            cell(card, columns: card.tvColumns)
        }
    }

    private func cell(_ card: HADashboardCard, columns: Int) -> some View {
        TVDashboardCardView(card: card)
            // Said again for the cards of a stack, which share the screen.
            .environment(\.tvIsPanel, isPanel)
            .frame(minHeight: card.tvRows.map(TVDashboardMetrics.height(rows:)))
            .layoutValue(key: TVDashboardGrid.Span.self, value: isPanel ? TVDashboardMetrics.columns : columns)
    }
}

#Preview {
    TVDashboardCardsView(cards: TVDashboardPreviewFixtures.view.sections[0].cards)
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
