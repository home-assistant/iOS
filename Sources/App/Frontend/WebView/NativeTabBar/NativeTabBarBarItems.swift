import Shared
import SwiftUI

/// What a tab showing a page puts in its bar where the bars run vertically: the avatar and the
/// notifications bell.
///
/// Whatever is drawn over a tab's page with a bar of its own (the App Labs native home) shows the
/// same items, so the bar does not change from one tab to the next.
@available(iOS 26, *)
struct NativeTabBarBarItems: ToolbarContent {
    let viewModel: NativeTabBarViewModel
    let avatar: UIImage
    /// False where the bar runs along the bottom: the avatar and the bell are in the More tab there.
    let isShown: Bool
    /// Whether the bell is among them. The native home shows the picture alone where there is no
    /// vertical bar to gather the tab's buttons in.
    var showsNotifications = true
    /// Whether they are in the native home's bar, which has no gear: the picture's menu has Settings then.
    var isInNativeHome = false

    var body: some ToolbarContent {
        if isShown {
            if let profile = viewModel.profileItem {
                NativeTabBarProfileToolbarItem(
                    viewModel: viewModel,
                    profile: profile,
                    avatar: avatar,
                    isInNativeHome: isInNativeHome
                )
            }
            if showsNotifications, let notifications = viewModel.notificationsItem {
                NativeTabBarNotificationsToolbarItem(
                    viewModel: viewModel,
                    notifications: notifications,
                    badgeColor: viewModel.badgeColor,
                    badgeTextColor: viewModel.badgeTextColor
                )
            }
        }
    }
}

@available(iOS 26, *)
#Preview {
    let viewModel = NativeTabBarViewModel.preview()
    NavigationStack {
        Color.clear
            .toolbar {
                NativeTabBarBarItems(
                    viewModel: viewModel,
                    avatar: NativeTabBarAvatarImage.circular(
                        nil,
                        initial: "B",
                        size: NativeTabBarAvatarImage.barButtonSize
                    ),
                    isShown: true
                )
            }
    }
}
