import Shared
import SwiftUI

/// A list of entities, one per row: the app's side of the frontend's `hui-entities-card`.
struct DashboardEntitiesCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let card: HADashboardEntitiesCard

    var body: some View {
        HAEntitiesCard(title: card.title) {
            ForEach(card.rows) { row in
                DashboardEntityRowView(row: row, entity: context.states.observable(for: row.entity))
            }
        }
    }
}

#Preview {
    DashboardEntitiesCardView(card: HADashboardEntitiesCard(value: [
        "entities": ["sensor.printer_ink", "switch.coffee_machine", "light.ceiling"],
    ]))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
