import SwiftUI

/// Cards one under the other, side by side or in a grid, below a title: the app's side of the
/// frontend's `hui-stack-card` and the three cards made from it.
struct DashboardStackCardView: View {
    enum Arrangement {
        case vertical
        case horizontal
        case grid
    }

    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    let stack: HADashboardStackCard
    let arrangement: Arrangement

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let title = stack.title, !title.isEmpty {
                Text(title)
                    .haFont(.cardHeader)
                    .haTextColor(.cardHeader)
                    .haThemedText()
                    .padding(.top, DesignSystem.Spaces.three)
                    .padding([.horizontal, .bottom], DesignSystem.Spaces.two)
                    .accessibilityAddTraits(.isHeader)
            }
            switch arrangement {
            case .vertical:
                VStack(spacing: gap("vertical-stack-card-gap", "stack-card-gap")) {
                    cards
                }
                .environment(\.haCardFillsHeight, false)
            case .horizontal:
                DashboardCardGrid(spacing: gap("horizontal-stack-card-gap", "stack-card-gap")) {
                    cards
                }
                .environment(\.haCardFillsHeight, true)
            case .grid:
                DashboardCardGrid(
                    columns: max(stack.columns, 1),
                    isSquare: stack.isSquare ?? true,
                    spacing: gap("grid-card-gap")
                ) {
                    cards
                }
                .environment(\.haCardFillsHeight, true)
            }
        }
    }

    /// The space between two cards: the first of the theme's variables that is set, or the frontend's 8.
    private func gap(_ variables: String...) -> CGFloat {
        let palette = palette ?? HAThemeStore.current
        let length = variables.lazy.compactMap { palette?.length($0, isDark: colorScheme == .dark) }.first
        return length.map { max(0, $0) } ?? DesignSystem.Spaces.one
    }

    private var cards: some View {
        ForEach(stack.cards) { card in
            DashboardCardView(card: card)
        }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: """
    type: grid
    title: Living room
    columns: 2
    cards:
      - type: button
        entity: light.ceiling
      - type: button
        entity: switch.coffee_machine
    """))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
