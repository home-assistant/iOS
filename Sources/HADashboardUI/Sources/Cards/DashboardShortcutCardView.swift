import SwiftUI

/// A shortcut to another page: the app's side of the frontend's `hui-shortcut-card`.
struct DashboardShortcutCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let card: HADashboardShortcutCard

    var body: some View {
        let path: String? = {
            if case let .navigate(path, _) = card.tapAction {
                return path
            }
            return nil
        }()
        HATileCard(
            icon: MaterialDesignIcons(serversideValueNamed: card.icon ?? "mdi:link", fallback: .linkIcon),
            color: DashboardColor.color(named: card.color) ?? FrontendColors.primaryColor.color,
            // Without a label the frontend names the page the shortcut leads to; its path is the
            // closest the app can get without the frontend's list of panels.
            primary: card.label ?? path ?? "",
            secondary: card.description,
            vertical: card.isVertical,
            isActive: true,
            onTap: { context.run(card.tapAction, doubleTap: card.doubleTapAction) },
            showsIconBackground: false
        )
        .haHoldAction(context.hold(card.holdAction))
    }
}

#Preview {
    DashboardShortcutCardView(card: DashboardPreviewFixtures.shortcut)
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
