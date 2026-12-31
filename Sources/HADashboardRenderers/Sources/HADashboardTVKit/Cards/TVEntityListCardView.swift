#if os(tvOS)
import SwiftUI

/// A card with a list of entities, as a grid of tiles under its title: the remote reaches each of
/// them, which it does not in rows of small controls.
struct TVEntityListCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let title: String?
    let rows: [HADashboardEntityRow]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let title, !title.isEmpty {
                TVCardText(text: title)
                    .font(.system(size: 31, weight: .semibold))
            }
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 380), spacing: TVDashboardMetrics.cardSpacing)],
                spacing: TVDashboardMetrics.cardSpacing
            ) {
                ForEach(rows) { row in
                    TVEntityTileView(TVEntityTile(row), entity: context.states.observable(for: row.entity))
                }
            }
        }
        .focusSection()
    }
}

#Preview {
    TVEntityListCardView(
        title: "Lights",
        rows: HADashboardEntitiesCard(value: ["entities": ["light.ceiling", "light.floor_lamp"]]).entityRows
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
