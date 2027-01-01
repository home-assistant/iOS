#if os(tvOS)
import SwiftUI

/// The `entity-filter` card: another card, given only the entities that meet the card's conditions. With
/// none, it is not there unless it says otherwise.
struct TVEntityFilterCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var states: DashboardStateStore

    private let card: HADashboardEntityFilterCard
    /// The configuration as written, whose entities are handed on.
    private let raw: HADashboardValue

    init(card: HADashboardEntityFilterCard, raw: HADashboardValue, states: DashboardStateStore) {
        self.card = card
        self.raw = raw
        self.states = states
    }

    var body: some View {
        let entities = EntityFilterRules.passing(
            card,
            rawEntities: (raw["entities"]?.arrayValue ?? []).filter { HADashboardFilterEntity(value: $0) != nil },
            context: context.conditionContext(viewColumns: TVDashboardMetrics.viewColumns)
        )
        // An empty list says nothing here, where a card with only a title is a hole in the page.
        if !entities.isEmpty {
            TVDashboardCardView(card: EntityFilterRules.innerCard(card.card, entities: entities))
        }
    }
}
#endif
