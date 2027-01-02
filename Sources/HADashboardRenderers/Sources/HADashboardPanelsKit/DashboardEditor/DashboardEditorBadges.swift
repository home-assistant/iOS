import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The badges of a view being edited (`hui-view-badges`), with the button that adds one.
struct DashboardEditorBadges: View {
    @EnvironmentObject private var model: DashboardEditorModel

    let viewIndex: Int
    var isCentered = true

    var body: some View {
        let list = DashboardConfigPath.view(viewIndex).appending("badges")
        let badges = model.document.items(in: list)
        let count = (try? model.document.count(at: list)) ?? 0
        FlowLayout(spacing: DesignSystem.Spaces.two, centersRows: isCentered) {
            ForEach(badges) { item in
                DashboardEditorBadge(item: item, count: count)
            }
            HABadge(icon: .plusIcon, iconOnly: !badges.isEmpty, action: { model.addBadge(toView: viewIndex) }) {
                Text(model.strings.addBadge)
            }
            .accessibilityLabel(model.strings.addBadge)
            .dashboardMoveDestination { dropped in
                model.drop(dropped, on: .end(ofList: list))
            }
        }
        .padding(.top, badges.isEmpty ? .zero : DashboardEditorMetrics.badgeOverhang)
        .frame(maxWidth: .infinity, alignment: isCentered ? .center : .leading)
    }
}

#Preview {
    DashboardEditorBadges(viewIndex: 0)
        .padding()
        .dashboardEditorPreview()
}
