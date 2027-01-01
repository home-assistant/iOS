import SwiftUI

/// A sidebar view: a wide column, and a narrow one beside it for the cards placed there. A narrow
/// screen has them all in one column, in the order they were written.
struct DashboardSidebarView: View {
    /// The frontend's `hui-sidebar-view`, less the margins around its cards.
    private static let twoColumnsWidth: CGFloat = 760
    private static let maximumMainWidth: CGFloat = 1612
    private static let sidebarWidth: CGFloat = 372

    let view: HADashboardView
    let width: CGFloat
    @StateObject private var drag = DashboardCardDrag()

    var body: some View {
        let cards = view.cards.filter { !$0.isDisabled }.map { DashboardReorderableCard($0, scope: "card") }
        let hasSidebar = width >= Self.twoColumnsWidth
        let main = DashboardCardCollection(list: ["cards"])
        let sidebar = DashboardCardCollection(list: ["cards"], column: 1)
        let arrangement = DashboardCardArrangement(hasSidebar ? [
            main: cards.filter { !Self.isInSidebar($0.card) },
            sidebar: cards.filter { Self.isInSidebar($0.card) },
        ] : [main: cards])
        let shown = (drag.preview ?? arrangement).cards
        VStack(spacing: DesignSystem.Spaces.one) {
            DashboardViewHeaderView(view: view)
            if hasSidebar {
                HStack(alignment: .top, spacing: DesignSystem.Spaces.one) {
                    DashboardCardColumn(cards: shown[main] ?? [], collection: main, drag: drag)
                        .frame(maxWidth: Self.maximumMainWidth)
                    DashboardCardColumn(cards: shown[sidebar] ?? [], collection: sidebar, drag: drag)
                        .frame(width: Self.sidebarWidth)
                }
            } else {
                DashboardCardColumn(cards: shown[main] ?? [], collection: main, drag: drag)
            }
        }
        .modifier(DashboardCardReorderModifier(arrangement: arrangement, drag: drag))
        .environment(\.dashboardViewColumns, hasSidebar ? 2 : 1)
        .padding(DesignSystem.Spaces.one)
        .frame(maxWidth: .infinity)
    }

    private static func isInSidebar(_ card: HADashboardCard) -> Bool {
        card.viewLayout?["position"]?.stringValue == "sidebar"
    }
}

#Preview {
    GeometryReader { proxy in
        ScrollView {
            DashboardSidebarView(view: DashboardPreviewFixtures.overview, width: proxy.size.width)
        }
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
