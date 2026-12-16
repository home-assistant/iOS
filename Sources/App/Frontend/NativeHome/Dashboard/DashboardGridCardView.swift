import Shared
import SwiftUI

/// A card in its cell of a section's grid: the size it asks for, and whether it shows at all.
struct DashboardGridCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let card: HADashboardCard
    /// The card's name as a transition source, unique in its view.
    let sourceID: String

    var body: some View {
        let size = card.gridSize
        let columns: Int? = {
            if case let .count(count) = size.columns {
                return count
            }
            return nil
        }()
        let rows: Int? = {
            if case let .count(count) = size.rows {
                return count
            }
            return nil
        }()
        if card.visibility.isEmpty {
            DashboardCardView(card: card)
                // A card given a number of rows fills them; one that is not hugs its content.
                .environment(\.haCardFillsHeight, rows != nil)
                .dashboardTapSource(id: sourceID)
                .haDashboardGridCell(columns: columns, rows: rows)
        } else {
            DashboardConditional(conditions: card.visibility, states: context.states) {
                DashboardCardView(card: card)
                    .environment(\.haCardFillsHeight, rows != nil)
                    .dashboardTapSource(id: sourceID)
                    .haDashboardGridCell(columns: columns, rows: rows)
            }
        }
    }
}

#Preview {
    HADashboardGrid {
        DashboardGridCardView(
            card: DashboardPreviewFixtures.card(yaml: "type: heading\nheading: Living room"),
            sourceID: "heading:Livingroom"
        )
        DashboardGridCardView(
            card: DashboardPreviewFixtures.card(yaml: "type: tile\nentity: light.ceiling"),
            sourceID: "entity:light.ceiling"
        )
        DashboardGridCardView(
            card: DashboardPreviewFixtures.card(yaml: "type: tile\nentity: lock.front_door"),
            sourceID: "entity:lock.front_door"
        )
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
