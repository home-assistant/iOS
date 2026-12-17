import Shared
import SwiftUI

/// The bell in the native home's bar: it opens the server's notifications, and counts them in the
/// frontend's accent colour the way the tab bar's bell does.
///
/// The count is the native home's own, the one the screen it opens lists.
struct NativeHomeNotificationsButton: View {
    private enum Constants {
        static let iconSize = CGSize(width: 24, height: 24)
        /// `--text-accent-color`, what the frontend writes in over its accent colour.
        static let textAccentColorName = "--text-accent-color"
    }

    @ObservedObject var viewModel: NativeHomeViewModel
    @Environment(\.colorScheme) private var colorScheme
    /// What this bell is called as a transition source, for the notifications to grow out of it.
    var sourceID: String?

    var body: some View {
        let count = viewModel.notifications.count
        let theme = Current.frontendTheme()
        let serverId = viewModel.server.identifier.rawValue
        let badgeColor = theme.color(FrontendColors.accentColor, for: serverId)
        let badgeTextColor = theme.color(of: Constants.textAccentColorName, fallback: .textPrimaryColor, for: serverId)
        Button {
            viewModel.showNotifications(from: sourceID)
        } label: {
            if viewModel.usesVerticalBar {
                // Gathered at the side of the screen with the profile picture, which only a label
                // is: the count is drawn into its picture.
                Label {
                    Text(L10n.NativeHome.Notifications.title)
                } icon: {
                    Image(uiImage: NativeHomeBellImage.image(
                        count: count,
                        glyphColor: UIColor.label.resolvedColor(
                            with: UITraitCollection(userInterfaceStyle: colorScheme == .dark ? .dark : .light)
                        ),
                        badgeColor: UIColor(badgeColor),
                        badgeTextColor: UIColor(badgeTextColor)
                    ))
                    .renderingMode(.original)
                }
            } else {
                // The image itself and not a `Label`: the bar draws a label's icon without what is
                // laid over it, and the count would be lost.
                Image(uiImage: MaterialDesignIcons.bellIcon.image(ofSize: Constants.iconSize, color: .label))
                    .renderingMode(.template)
                    .overlay(alignment: .topTrailing) {
                        NativeTabBarNotificationsBadge(count: count, color: badgeColor, textColor: badgeTextColor)
                    }
            }
        }
        // The bell is the colour of the bar's other glyphs; the accent is for its badge.
        .tint(.primary)
        .accessibilityLabel(L10n.NativeHome.Notifications.title)
        .accessibilityValue(NativeTabBarNotificationsBadge.text(for: count))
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
