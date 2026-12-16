import Shared
import SwiftUI

/// A section of a dashboard view: its cards on the section's grid. The app's side of the
/// frontend's `hui-grid-section`.
struct DashboardSectionView: View {
    let section: HADashboardSection
    /// How many columns of the view the section ends up spanning, which may be fewer than it
    /// asked for on a narrow screen. Its grid has twelve columns for each.
    let columnSpan: Int

    var body: some View {
        HADashboardGrid(columns: HADashboardGrid.sectionColumns * max(1, columnSpan)) {
            ForEach(section.cards) { card in
                DashboardGridCardView(card: card, sourceID: "\(section.id)/\(card.id)")
            }
        }
    }
}

#Preview {
    ScrollView {
        if let section = DashboardPreviewFixtures.view(atPath: "areas-living_room").sections.first {
            DashboardSectionView(section: section, columnSpan: 1)
                .padding()
        }
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
