import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// A badge of a view being edited (`hui-badge-edit-mode`).
struct DashboardEditorBadge: View {
    @EnvironmentObject private var model: DashboardEditorModel
    @State private var isTargeted = false

    let item: DashboardDocumentItem
    /// How many badges the view has.
    let count: Int

    var body: some View {
        HACardEditFrame(
            cornerRadius: DashboardEditorMetrics.badgeCornerRadius,
            overhang: DashboardEditorMetrics.badgeOverhang
        ) {
            model.perform(.edit, at: item.path)
        } content: {
            DashboardBadgePreview(badge: HADashboardParser.badge(from: item.value))
        } corner: {
            Menu {
                DashboardEditorMenuItems(
                    actions: DashboardEditMenu.badge(index: item.path.index ?? 0, count: count),
                    path: item.path
                )
            } label: {
                HAEditCornerLabel()
            }
            .accessibilityLabel(model.strings.moreOptions)
        }
        .dashboardMovable(model.dragged(item.path))
        .dashboardMoveDestination { dropped in
            model.drop(dropped, on: .item(item.path))
        } isTargeted: { isTargeted = $0 }
        .opacity(isTargeted ? DashboardEditorMetrics.targetedOpacity : 1)
    }
}

#Preview {
    DashboardEditorBadge(
        item: DashboardDocumentItem(
            path: DashboardConfigPath(string: "views/0/badges/0"),
            value: ["type": "entity", "entity": "light.ceiling"]
        ),
        count: 2
    )
    .padding()
    .dashboardEditorPreview()
}
