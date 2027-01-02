#if os(watchOS)
import HADashboardKit
import SwiftUI

/// A card with a list of entities: a tile for each, under its title.
struct WatchEntityListCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    let title: String?
    let rows: [HADashboardEntityRow]

    var body: some View {
        VStack(alignment: .leading, spacing: WatchDashboardMetrics.cardSpacing) {
            if let title, !title.isEmpty {
                Text(title)
                    .font(.system(.footnote, design: .rounded).weight(.semibold))
                    .foregroundStyle(theme.color(.secondaryText))
                    .padding(.horizontal, 4)
            }
            ForEach(rows) { row in
                WatchEntityTileView(WatchEntityTile(row), entity: context.states.observable(for: row.entity))
            }
        }
    }
}

#Preview {
    WatchEntityListCardView(
        title: "Lights",
        rows: HADashboardEntitiesCard(value: ["entities": ["light.ceiling", "light.floor_lamp"]]).entityRows
    )
    .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
