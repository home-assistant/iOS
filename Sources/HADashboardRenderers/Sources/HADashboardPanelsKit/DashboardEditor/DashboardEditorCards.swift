import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// A view that lays out its own cards while it is edited (`hui-masonry-view`, `hui-sidebar-view`,
/// `hui-panel-view`): its badges, its cards in the order and column they are shown in, and the button
/// that adds one.
struct DashboardEditorCards: View {
    @EnvironmentObject private var model: DashboardEditorModel

    let viewIndex: Int
    let place: DashboardEditPlace
    /// The whole width the view has, margins included.
    let width: CGFloat

    private var list: DashboardConfigPath {
        .view(viewIndex).appending("cards")
    }

    var body: some View {
        let cards = model.document.items(in: list)
        VStack(spacing: DesignSystem.Spaces.two) {
            switch place {
            case .panel:
                panel(cards)
            case .sidebarView:
                DashboardEditorBadges(viewIndex: viewIndex)
                sidebar(cards)
                addButton
            default:
                DashboardEditorBadges(viewIndex: viewIndex)
                column(cards)
                addButton
            }
        }
        .padding(DesignSystem.Spaces.two)
        .frame(maxWidth: maximumWidth)
        .frame(maxWidth: .infinity)
    }

    private var isTwoColumns: Bool {
        place == .sidebarView && width >= DashboardEditorMetrics.twoColumnsWidth
    }

    private var maximumWidth: CGFloat? {
        switch place {
        case .panel: nil
        case .sidebarView where isTwoColumns: HADashboardColumns.maximumColumnWidth * 2
        default: HADashboardColumns.maximumColumnWidth
        }
    }

    /// Only the first card is shown, and a warning when there are more, as in the frontend.
    @ViewBuilder
    private func panel(_ cards: [DashboardDocumentItem]) -> some View {
        if cards.count > 1 {
            HAAlertView(model.strings.panelShowsOneCard, alertType: .warning)
        }
        if let card = cards.first {
            column([card])
        } else {
            addButton
        }
    }

    @ViewBuilder
    private func sidebar(_ cards: [DashboardDocumentItem]) -> some View {
        let main = cards.filter { !Self.isInSidebar($0) }
        let side = cards.filter(Self.isInSidebar)
        if isTwoColumns {
            HStack(alignment: .top, spacing: DesignSystem.Spaces.three) {
                column(main)
                    .frame(maxWidth: .infinity)
                column(side)
                    .frame(maxWidth: .infinity)
            }
        } else {
            column(main)
            if !main.isEmpty, !side.isEmpty {
                Divider()
            }
            column(side)
        }
    }

    private func column(_ cards: [DashboardDocumentItem]) -> some View {
        let count = (try? model.document.count(at: list)) ?? cards.count
        return VStack(spacing: DesignSystem.Spaces.two) {
            ForEach(cards) { item in
                DashboardEditorCard(
                    item: item,
                    card: HADashboardParser.card(from: item.value),
                    place: place,
                    count: count
                )
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var addButton: some View {
        HAAddCardButton(model.strings.addCard, showsTitle: true) {
            model.addCard(to: list)
        }
        .fixedSize(horizontal: false, vertical: true)
        .dashboardMoveDestination { dropped in
            model.drop(dropped, on: .end(ofList: list))
        }
    }

    private static func isInSidebar(_ item: DashboardDocumentItem) -> Bool {
        item.value["view_layout"]?["position"]?.stringValue == "sidebar"
    }
}

#Preview {
    ScrollView {
        DashboardEditorCards(viewIndex: 1, place: .column, width: 390)
    }
    .dashboardEditorPreview()
}
