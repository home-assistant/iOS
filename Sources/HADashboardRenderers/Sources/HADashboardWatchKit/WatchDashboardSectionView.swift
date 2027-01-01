#if os(watchOS)
import HADashboardKit
import SwiftUI

/// A section of a view.
struct WatchDashboardSectionView: View {
    @EnvironmentObject private var context: DashboardContext
    let section: HADashboardSection

    var body: some View {
        Group {
            // A section whose cards all have conditions is there only while one of them shows, so that a
            // hidden one leaves no gap, nor a heading over nothing.
            if let alternatives = Self.cardConditions(section.watchCards) {
                WatchDashboardConditional(anyOf: alternatives, states: context.states) {
                    WatchDashboardCardsView(cards: section.watchCards)
                }
            } else {
                WatchDashboardCardsView(cards: section.watchCards)
            }
        }
        .dashboardTheme(named: section.theme)
    }

    /// What decides whether each card shows, or `nil` when the section always does.
    static func cardConditions(_ cards: [HADashboardCard]) -> [[HADashboardCondition]]? {
        let alternatives = cards.filter { !$0.isHeading }.map { card in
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
    ScrollView {
        WatchDashboardSectionView(section: WatchDashboardPreviewFixtures.view.sections[0])
    }
    .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
