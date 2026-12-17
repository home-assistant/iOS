import SwiftUI

/// A section of a dashboard view: its cards on the section's grid. The app's side of the
/// frontend's `hui-grid-section`.
struct DashboardSectionView: View {
    let section: HADashboardSection
    /// How many columns of the view the section ends up spanning, which may be fewer than it
    /// asked for on a narrow screen. Its grid has twelve columns for each.
    let columnSpan: Int
    /// Whether the section sits beside one with a background, and is moved to stay in line
    /// with it.
    var alignsWithBackground = false

    var body: some View {
        // The section's background is its container's, as in the frontend (`section-container`):
        // it takes a little space around the cards, in a rounded panel.
        let background = DashboardSectionBackground(section.raw["background"])
        HADashboardGrid(columns: HADashboardGrid.sectionColumns * max(1, columnSpan)) {
            ForEach(section.cards) { card in
                DashboardGridCardView(card: card, sourceID: "\(section.id)/\(card.id)")
            }
        }
        .padding(background == nil ? .zero : DashboardSectionBackground.padding)
        .background {
            if let background {
                RoundedRectangle(cornerRadius: DashboardSectionBackground.cornerRadius)
                    .fill(background.fill)
            }
        }
        .padding(.vertical, alignsWithBackground ? DashboardSectionBackground.padding : .zero)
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
