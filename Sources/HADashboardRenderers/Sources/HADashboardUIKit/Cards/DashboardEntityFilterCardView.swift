import SwiftUI

/// The `entity-filter` card: another card, an `entities` card unless it names one, given only the
/// entities that meet the card's conditions or state filters, as the frontend's
/// `hui-entity-filter-card` does. With none through, the card is shown empty, or not at all when
/// it says `show_empty: false`.
struct DashboardEntityFilterCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardViewColumns) private var viewColumns
    @ObservedObject private var states: DashboardStateStore
    private let card: HADashboardEntityFilterCard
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
            context: context.conditionContext(viewColumns: viewColumns)
        )
        if !entities.isEmpty || card.showsEmpty != false {
            DashboardCardView(card: EntityFilterRules.innerCard(card.card, entities: entities))
        }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: """
    type: entity-filter
    entities: [light.ceiling, light.floor_lamp, switch.coffee_machine]
    state_filter: ["on"]
    card:
      title: On now
    """))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
