import SwiftUI

/// A list of entities, one per row, with a switch for all of them in its header: the app's side of
/// the frontend's `hui-entities-card`.
struct DashboardEntitiesCardView: View {
    @EnvironmentObject private var context: DashboardContext
    /// The header's switch follows every entity of the card, so the card is redrawn with the
    /// dashboard's aggregate cards.
    @ObservedObject private var states: DashboardStateStore

    private let card: HADashboardEntitiesCard

    init(card: HADashboardEntitiesCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        let toggle = headerToggle
        HAEntitiesCard(title: card.title, headerToggle: toggle) {
            ForEach(card.rows) { row in
                DashboardRowView(
                    row: row,
                    isFirst: row.id == card.rows.first?.id && card.title == nil && toggle == nil
                )
            }
        }
    }

    /// The switch for all of the card's entities, or `nil` when there is none to switch.
    private var headerToggle: Binding<Bool>? {
        guard EntitiesHeaderToggle.isShown(on: card) else {
            return nil
        }
        let entities = EntitiesHeaderToggle.entityIds(of: card).compactMap(states.entity)
        guard !entities.isEmpty else {
            return nil
        }
        return Binding(
            get: { EntitiesHeaderToggle.isOn(entities) },
            set: { isOn in
                for call in EntitiesHeaderToggle.calls(turningOn: isOn, entities) {
                    context.perform(.performAction(call))
                }
            }
        )
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(
        yaml: "type: entities\ntitle: Kitchen\nentities:\n  - sensor.printer_ink\n  - switch.coffee_machine\n  - light.ceiling"
    ))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
