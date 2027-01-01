import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// A card of a dashboard being edited (`hui-card-edit-mode`): as the dashboard draws it, with the menu
/// that edits it on its corner. A tap edits it, and it can be dragged to another card's place.
struct DashboardEditorCard: View {
    @EnvironmentObject private var model: DashboardEditorModel
    @State private var isTargeted = false

    let item: DashboardDocumentItem
    let card: HADashboardCard
    let place: DashboardEditPlace
    /// How many cards its list has, for the only one of a header or a footer `nil`.
    var count: Int?

    init(item: DashboardDocumentItem, card: HADashboardCard, place: DashboardEditPlace, count: Int? = nil) {
        self.item = item
        self.card = card
        self.place = place
        self.count = count
    }

    var body: some View {
        if count == nil {
            frame
        } else {
            frame
                .dashboardMovable(model.dragged(item.path))
                .dashboardMoveDestination { dropped in
                    model.drop(dropped, on: .item(item.path))
                } isTargeted: { isTargeted = $0 }
                .opacity(isTargeted ? DashboardEditorMetrics.targetedOpacity : 1)
        }
    }

    private var frame: some View {
        let actions = DashboardEditMenu.card(
            in: place,
            index: item.path.index,
            count: count ?? 1,
            canPaste: model.clipboard.card != nil
        )
        return HACardEditFrame(onTap: actions.contains(.edit) ? { model.perform(.edit, at: item.path) } : nil) {
            DashboardCardPreview(card: card)
        } corner: {
            Menu {
                DashboardEditorMenuItems(actions: actions, path: item.path, place: place)
            } label: {
                HAEditCornerLabel()
            }
            .accessibilityLabel(model.strings.moreOptions)
        }
    }
}

#Preview {
    DashboardEditorCard(
        item: DashboardDocumentItem(path: DashboardConfigPath(string: "views/0/sections/0/cards/0"), value: .null),
        card: HADashboardParser.card(from: ["type": "tile", "entity": "light.ceiling"]),
        place: .section,
        count: 2
    )
    .padding()
    .dashboardEditorPreview()
}
