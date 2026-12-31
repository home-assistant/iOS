#if os(tvOS)
import SwiftUI

/// A section of a view: its cards on the grid, which the remote enters and leaves as a whole.
struct TVDashboardSectionView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.tvShowsCustomCards) private var showsCustomCards

    let section: HADashboardSection

    var body: some View {
        Group {
            // A section whose cards all have conditions is there only while one of them shows, so
            // that a hidden one leaves no gap.
            if let alternatives = Self.cardConditions(section.cards, showsCustomCards: showsCustomCards) {
                TVDashboardConditional(anyOf: alternatives, states: context.states) {
                    TVDashboardCardsView(cards: section.cards)
                }
            } else {
                TVDashboardCardsView(cards: section.cards)
            }
        }
        .dashboardTheme(named: section.theme)
    }

    /// What decides whether each card shows, or `nil` when the section always does.
    static func cardConditions(
        _ cards: [HADashboardCard],
        showsCustomCards: Bool
    ) -> [[HADashboardCondition]]? {
        // A heading over cards that are all hidden is no reason to show the section.
        let cards = cards.filter { !$0.isDisabled && $0.isOnTV(showsCustomCards: showsCustomCards) }
        let deciding = cards.filter { !$0.isHeading }
        let alternatives = (deciding.isEmpty ? cards : deciding).map { card in
            if case let .conditional(conditional) = card.content {
                return card.visibility + conditional.conditions
            }
            return card.visibility
        }
        guard !alternatives.isEmpty, alternatives.allSatisfy({ !$0.isEmpty }) else {
            return nil
        }
        return alternatives
    }
}

#Preview {
    TVDashboardSectionView(section: TVDashboardPreviewFixtures.view.sections[0])
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
