import SwiftUI

/// A shortcut to another page: the app's side of the frontend's `hui-shortcut-card`.
struct DashboardShortcutCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let card: HADashboardShortcutCard

    var body: some View {
        let defaults = context.shortcutDefaults(for: card.tapAction)
        HATileCard(
            icon: MaterialDesignIcons(serversideValueNamed: card.icon ?? defaults.icon, fallback: .linkIcon),
            color: DashboardColor.color(named: card.color) ?? .haPrimary,
            // Without a label the shortcut is called by the page it leads to.
            primary: card.label.flatMap { $0.isEmpty ? nil : $0 } ?? defaults.label,
            secondary: card.description,
            vertical: card.isVertical,
            isActive: true,
            onTap: { context.run(card.tapAction, doubleTap: card.doubleTapAction) },
            showsIconBackground: false
        )
        .haHoldAction(context.hold(card.holdAction))
        .task(id: card.tapAction) {
            if card.label?.isEmpty != false || card.icon == nil {
                await context.loadShortcutDefaults(for: card.tapAction)
            }
        }
    }
}

#Preview {
    DashboardShortcutCardView(card: DashboardPreviewFixtures.shortcut)
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
