import SwiftUI

/// The `shortcut` badge: an icon and a few words that act on a tap.
struct DashboardShortcutBadgeView: View {
    @EnvironmentObject private var context: DashboardContext

    let badge: HADashboardShortcutBadge

    var body: some View {
        // Without words of its own the shortcut is called by the page it leads to.
        let defaults = context.shortcutDefaults(for: badge.tapAction)
        let text = (badge.text.flatMap { $0.isEmpty ? nil : $0 } ?? defaults.label)
            .trimmingCharacters(in: .whitespaces)
        HABadge(
            icon: MaterialDesignIcons(serversideValueNamed: badge.icon ?? defaults.icon, fallback: .linkIcon),
            color: DashboardColor.color(named: badge.color) ?? .secondary,
            iconOnly: text.isEmpty,
            action: badge.tapAction?.isActionable == true ? { context.run(
                badge.tapAction,
                doubleTap: badge.doubleTapAction
            ) } : nil
        ) {
            Text(text)
        }
        .haHoldAction(context.hold(badge.holdAction), isOverButton: true)
        .accessibilityLabel(text)
        .task(id: badge.tapAction) {
            if badge.text?.isEmpty != false || badge.icon == nil {
                await context.loadShortcutDefaults(for: badge.tapAction)
            }
        }
    }
}

#Preview {
    DashboardShortcutBadgeView(badge: HADashboardShortcutBadge(value: [
        "text": "Doorbell",
        "icon": "mdi:doorbell",
        "tap_action": ["action": "navigate", "navigation_path": "/lovelace/door"],
    ]))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
