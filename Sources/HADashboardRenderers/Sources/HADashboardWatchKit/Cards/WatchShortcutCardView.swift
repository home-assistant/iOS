#if os(watchOS)
import HADashboardKit
import HAIconicKit
import SwiftUI

/// A tile that leads to another page or runs an action, and is about no entity. Left out when there is
/// no such page on the watch.
struct WatchShortcutCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.watchDashboardNavigation) private var navigation

    let label: String?
    var detail: String?
    let icon: String?
    let color: String?
    let tapAction: HADashboardAction?

    init(_ card: HADashboardShortcutCard) {
        self.label = card.label ?? card.description
        self.detail = card.label == nil ? nil : card.description
        self.icon = card.icon
        self.color = card.color
        self.tapAction = card.tapAction
    }

    /// A `button` card with no entity.
    init(_ card: HADashboardButtonCard) {
        if case let .text(text) = card.name {
            self.label = text
        } else {
            self.label = nil
        }
        self.icon = card.icon
        self.color = card.color
        self.tapAction = card.tapAction
    }

    var body: some View {
        if navigation.isAvailable(tapAction) {
            WatchCompactTile(
                icon: MaterialDesignIcons(serversideValueNamed: icon ?? "", fallback: .gestureTapButtonIcon),
                color: theme.color(named: color) ?? theme.color(.primary),
                primary: label ?? context.strings.run,
                secondary: detail,
                onTap: { context.run(tapAction) }
            )
        }
    }
}

#Preview {
    WatchShortcutCardView(HADashboardShortcutCard(value: [
        "label": "Rooms", "icon": "mdi:sofa", "tap_action": ["action": "navigate", "navigation_path": "rooms"],
    ]))
    .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
