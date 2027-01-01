import SwiftUI

/// A card in its cell of a section's grid: the size it asks for, and whether it shows at all.
struct DashboardGridCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let item: DashboardReorderableCard
    /// The list of the view the card is in, from the view on. `nil` for one that stays where it is.
    var list: DashboardConfigPath?
    /// Moves the view's cards. `nil` where they stay.
    var drag: DashboardCardDrag?

    init(item: DashboardReorderableCard, list: DashboardConfigPath? = nil, drag: DashboardCardDrag? = nil) {
        self.item = item
        self.list = list
        self.drag = drag
    }

    var body: some View {
        let card = item.card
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
                .dashboardTapSource(id: item.id)
                .dashboardCardDrag(item, in: list, drag: drag)
                .haDashboardGridCell(columns: columns, rows: rows)
        } else {
            DashboardConditional(conditions: card.visibility, states: context.states) {
                DashboardCardView(card: card)
                    .environment(\.haCardFillsHeight, rows != nil)
                    .dashboardTapSource(id: item.id)
                    .dashboardCardDrag(item, in: list, drag: drag)
                    .haDashboardGridCell(columns: columns, rows: rows)
            }
        }
    }
}

#Preview {
    HADashboardGrid {
        DashboardGridCardView(
            item: DashboardReorderableCard(
                DashboardPreviewFixtures.card(yaml: "type: heading\nheading: Living room"),
                scope: "section"
            )
        )
        DashboardGridCardView(
            item: DashboardReorderableCard(
                DashboardPreviewFixtures.card(yaml: "type: tile\nentity: light.ceiling"),
                scope: "section"
            )
        )
        DashboardGridCardView(
            item: DashboardReorderableCard(
                DashboardPreviewFixtures.card(yaml: "type: tile\nentity: lock.front_door"),
                scope: "section"
            )
        )
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
