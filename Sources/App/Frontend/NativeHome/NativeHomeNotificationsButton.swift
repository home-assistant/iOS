import Shared
import SwiftUI

/// The bell in the native home's bar: it opens the server's notifications, with their count in the
/// bar item's own badge.
///
/// The count is the native home's own, the one the screen it opens lists.
struct NativeHomeNotificationsButton: View {
    private enum Constants {
        static let iconSize = CGSize(width: 24, height: 24)
        /// `--text-accent-color`, what the frontend writes in over its accent colour.
        static let textAccentColorName = "--text-accent-color"
    }

    @ObservedObject var viewModel: NativeHomeViewModel
    /// What this bell is called as a transition source, for the notifications to grow out of it.
    var sourceID: String?

    var body: some View {
        let count = viewModel.notifications.count
        if #available(iOS 26.0, *) {
            // The bar badges its own items, at the side of the screen as well as across the top. The
            // count is handed over already written: a number left for the bar to format is written
            // through an attributed string, whose first use took the main thread for tens of
            // milliseconds right as the home came on screen.
            button(count: count)
                .badge(count > 0 ? Text(verbatim: count.formatted()) : nil)
        } else {
            button(count: count)
        }
    }

    private func button(count: Int) -> some View {
        Button {
            viewModel.showNotifications(from: sourceID)
        } label: {
            if #available(iOS 26.0, *) {
                Label {
                    Text(L10n.NativeHome.Notifications.title)
                } icon: {
                    Image(uiImage: MaterialDesignIcons.bellIcon.image(ofSize: Constants.iconSize, color: .label))
                        .renderingMode(.template)
                }
            } else {
                // Before iOS 26 a bar's item has no badge: the count is laid over the bell, and the
                // bell is the image itself, as the bar draws a label's icon without what is over it.
                Image(uiImage: MaterialDesignIcons.bellIcon.image(ofSize: Constants.iconSize, color: .label))
                    .renderingMode(.template)
                    .overlay(alignment: .topTrailing) {
                        legacyBadge(count: count)
                    }
            }
        }
        // The bell is the colour of the bar's other glyphs.
        .tint(.primary)
        .accessibilityLabel(L10n.NativeHome.Notifications.title)
        .accessibilityValue(NativeTabBarNotificationsBadge.text(for: count))
    }

    private func legacyBadge(count: Int) -> some View {
        let theme = Current.frontendTheme()
        let serverId = viewModel.server.identifier.rawValue
        return NativeTabBarNotificationsBadge(
            count: count,
            color: theme.color(FrontendColors.accentColor, for: serverId),
            textColor: theme.color(of: Constants.textAccentColorName, fallback: .textPrimaryColor, for: serverId)
        )
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NativeHomeNotificationsButton(viewModel: NativeHomeViewModel(server: ServerFixture.standard))
                }
            }
    }
}
