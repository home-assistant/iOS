import SwiftUI

/// The `shortcut` badge: an icon and a few words that act on a tap.
struct DashboardShortcutBadgeView: View {
    @EnvironmentObject private var context: DashboardContext

    let badge: HADashboardShortcutBadge

    var body: some View {
        // Without words of its own the frontend names what the shortcut leads to; a path is the
        // closest the app can get without the frontend's list of panels.
        let path: String? = {
            if case let .navigate(path, _) = badge.tapAction {
                return path
            }
            return nil
        }()
        let text = (badge.text ?? path ?? "").trimmingCharacters(in: .whitespaces)
        HABadge(
            icon: MaterialDesignIcons(serversideValueNamed: badge.icon ?? "mdi:link", fallback: .linkIcon),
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
