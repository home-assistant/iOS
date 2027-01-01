import SwiftUI

/// A section of a dashboard view: its cards on the section's grid. The app's side of the
/// frontend's `hui-grid-section`.
struct DashboardSectionView: View {
    @EnvironmentObject private var context: DashboardContext
    let section: HADashboardSection
    /// How many columns of the view the section ends up spanning, which may be fewer than it
    /// asked for on a narrow screen. Its grid has twelve columns for each.
    let columnSpan: Int
    /// Whether the section sits beside one with a background, and is moved to stay in line
    /// with it.
    var alignsWithBackground = false
    /// The section's list of cards, from the view on. `nil` when they stay where they are.
    var list: DashboardConfigPath?
    /// Moves the view's cards. `nil` where they stay.
    var drag: DashboardCardDrag?
    /// The cards while one of the view is dragged. `nil` for the section's own.
    var previewCards: [DashboardReorderableCard]?

    var body: some View {
        // A section whose cards all have conditions is there only while one of them shows, so a
        // hidden one leaves no gap (nor an empty panel) between the others, as in the frontend.
        if let alternatives = Self.cardConditions(section.cards.filter { !$0.isDisabled }) {
            DashboardAnyConditional(anyOf: alternatives, states: context.states) {
                themedBody
            }
        } else {
            themedBody
        }
    }

    static func cards(of section: HADashboardSection) -> [DashboardReorderableCard] {
        section.cards.filter { !$0.isDisabled }.map { DashboardReorderableCard($0, scope: section.id) }
    }

    private var themedBody: some View {
        // A section can name a theme of its own, which its cards are drawn in.
        sectionBody
            .dashboardTheme(section.theme)
    }

    /// What decides whether each card shows: its visibility, and a `conditional` card's own
    /// conditions. `nil` when a card always shows, or there are no cards, and so the section does.
    static func cardConditions(_ cards: [HADashboardCard]) -> [[HADashboardCondition]]? {
        let alternatives = cards.map { card in
            if case let .conditional(conditional) = card.content {
                return card.visibility + conditional.conditions
            }
            return card.visibility
        }
        guard !alternatives.isEmpty, alternatives.allSatisfy({ !$0.isEmpty }) else {
            return nil
        }
        return alternatives
    }

    @ViewBuilder private var sectionBody: some View {
        // The section's background is its container's, as in the frontend (`section-container`):
        // it takes a little space around the cards, in a rounded panel.
        let background = section.background
        let grid = HADashboardGrid(columns: HADashboardGrid.sectionColumns * max(1, columnSpan)) {
            ForEach(previewCards ?? Self.cards(of: section)) { item in
                DashboardGridCardView(item: item, list: list, drag: drag)
            }
        }
        Group {
            if let background {
                HASectionPanel(fill: background.fill) { grid }
            } else {
                grid
            }
        }
        .padding(.vertical, alignsWithBackground ? HADashboardSectionBackground.padding : .zero)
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
