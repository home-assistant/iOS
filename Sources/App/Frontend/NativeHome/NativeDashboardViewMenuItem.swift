import Shared
import SwiftUI

/// The menu of a dashboard's views as an item of the bar, in a container of its own at the
/// leading end, where the screen's title would be.
struct NativeDashboardViewMenuItem: ToolbarContent {
    let title: String
    let views: [NativeDashboardViewChoice]
    let selection: String
    let onSelect: (String) -> Void
    var placement: ToolbarItemPlacement = .topBarLeading

    var body: some ToolbarContent {
        // It names the page, so it stays in the bar across the top on a phone that gathers its
        // buttons at the side.
        if #available(iOS 27.1, *) {
            item.axisBehavior(.horizontalOnly)
        } else {
            item
        }
    }

    private var item: some ToolbarContent {
        ToolbarItem(placement: placement) {
            NativeDashboardViewMenu(title: title, views: views, selection: selection, onSelect: onSelect)
        }
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                NativeDashboardViewMenuItem(
                    title: "Home",
                    views: [NativeDashboardViewChoice(DashboardPreviewFixtures.overview)],
                    selection: DashboardPreviewFixtures.overview.id,
                    onSelect: { _ in }
                )
            }
    }
}
