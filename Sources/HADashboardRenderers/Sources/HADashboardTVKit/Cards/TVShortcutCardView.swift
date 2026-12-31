#if os(tvOS)
import SwiftUI

/// A tile that leads to another page or runs an action.
struct TVShortcutCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let shortcut: TVShortcut

    var body: some View {
        TVTile(
            icon: MaterialDesignIcons(serversideValueNamed: shortcut.icon ?? "", fallback: .gestureTapButtonIcon),
            color: theme.color(named: shortcut.color) ?? theme.color(.primary),
            primary: shortcut.label,
            secondary: shortcut.description,
            action: { context.run(shortcut.tapAction) }
        )
    }
}

#Preview {
    TVShortcutCardView(shortcut: TVShortcut(HADashboardShortcutCard(value: ["label": "Rooms", "icon": "mdi:sofa"])))
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
