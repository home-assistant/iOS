import SwiftUI

/// A masonry view: its cards flowed into as many columns as fit, by the frontend's rules.
struct DashboardMasonryView: View {
    /// The view keeps its cards in one list, whichever column they come in.
    static let collection = DashboardCardCollection(list: ["cards"])

    @EnvironmentObject private var context: DashboardContext
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    let view: HADashboardView
    let width: CGFloat
    @StateObject private var drag = DashboardCardDrag()

    var body: some View {
        let cards = view.cards.filter { !$0.isDisabled }
        let count = HADashboardMasonry.columnCount(width: width, cardCount: cards.count)
        let arrangement = Self.arrangement(of: cards)
        let columns = Self.columns(of: drag.preview ?? arrangement, count: count, needsKeypad: needsKeypad)
        let metrics = HADashboardMasonryMetrics(
            palette: palette ?? HAThemeStore.current,
            isDark: colorScheme == .dark,
            width: width
        )
        VStack(spacing: DesignSystem.Spaces.one) {
            DashboardViewHeaderView(view: view)
            HStack(alignment: .top, spacing: metrics.columnSpacing) {
                ForEach(columns.indices, id: \.self) { index in
                    DashboardCardColumn(
                        cards: columns[index],
                        spacing: metrics.cardSpacing,
                        collection: Self.collection,
                        drag: drag
                    )
                    .frame(maxWidth: metrics.maximumColumnWidth)
                }
            }
        }
        .modifier(DashboardCardReorderModifier(arrangement: arrangement, drag: drag))
        .environment(\.dashboardViewColumns, count)
        .padding(EdgeInsets(
            top: metrics.top,
            leading: metrics.leading,
            bottom: metrics.bottom,
            trailing: metrics.trailing
        ))
        .frame(maxWidth: .infinity)
    }

    static func arrangement(of cards: [HADashboardCard]) -> DashboardCardArrangement {
        DashboardCardArrangement([collection: cards.map { DashboardReorderableCard($0, scope: "card") }])
    }

    /// The cards of each column. A card that is moved is flowed with the others, as it will be once it is
    /// saved: it can come in another column than the one of the card it was put beside.
    static func columns(
        of arrangement: DashboardCardArrangement,
        count: Int,
        needsKeypad: (String) -> Bool
    ) -> [[DashboardReorderableCard]] {
        let cards = arrangement.cards[collection] ?? []
        return HADashboardMasonry.columns(
            sizes: cards.map { $0.card.masonrySize(needsKeypad: needsKeypad) },
            count: count
        ).map { $0.map { cards[$0] } }
    }

    /// An alarm that is not known yet counts as one with a keypad, as in the frontend.
    private func needsKeypad(_ entityId: String) -> Bool {
        guard let entity = context.states.entity(entityId) else { return true }
        return DashboardEntityAttributes(entity).string("code_format") == AlarmPanelRules.numberCodeFormat
    }
}

#Preview {
    GeometryReader { proxy in
        ScrollView {
            DashboardMasonryView(view: DashboardPreviewFixtures.overview, width: proxy.size.width)
        }
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
