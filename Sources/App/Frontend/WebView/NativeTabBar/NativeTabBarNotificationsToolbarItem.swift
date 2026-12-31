import Shared
import SwiftUI

/// The notifications bell at the trailing end of a tab's bar, badged with the count in the frontend's accent colour.
@available(iOS 26, *)
struct NativeTabBarNotificationsToolbarItem: ToolbarContent {
    private enum Constants {
        static let iconSize = CGSize(width: 24, height: 24)
    }

    let viewModel: NativeTabBarViewModel
    let notifications: MacSidebarItem
    let badgeColor: Color
    let badgeTextColor: Color

    var body: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                viewModel.open(notifications)
            } label: {
                // The image itself and not a `Label`: the bar draws a label's icon without what is
                // laid over it, and the count would be lost.
                // The bitmap itself is a template: a menu the bar folds into ignores SwiftUI's mode.
                Image(
                    uiImage: notifications.icon.image(ofSize: Constants.iconSize, color: .label)
                        .withRenderingMode(.alwaysTemplate)
                )
                .overlay(alignment: .topTrailing) {
                    NativeTabBarNotificationsBadge(
                        count: notifications.badge,
                        color: badgeColor,
                        textColor: badgeTextColor
                    )
                }
            }
            // The bell is the colour of the bar's other glyphs; the accent is for its badge.
            .tint(.primary)
            .accessibilityLabel(notifications.title)
            .accessibilityValue(NativeTabBarNotificationsBadge.text(for: notifications.badge))
        }
    }
}

@available(iOS 26, *)
#Preview {
    let viewModel = NativeTabBarViewModel.preview()
    let notifications = viewModel.notificationsItem.map { with($0) { $0.badge = 3 } }
    NavigationStack {
        Color.clear
            .toolbar {
                if let notifications {
                    NativeTabBarNotificationsToolbarItem(
                        viewModel: viewModel,
                        notifications: notifications,
                        badgeColor: viewModel.pageBadgeColor,
                        badgeTextColor: viewModel.pageBadgeTextColor
                    )
                }
            }
    }
}
