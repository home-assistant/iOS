import Shared
import SwiftUI

/// What a tab showing a page puts in its bar where the bars run vertically: the avatar and the
/// notifications bell.
///
/// Whatever is drawn over a tab's page with a bar of its own (the App Labs native home) shows the
/// avatar from here too, so the bar does not change from one tab to the next.
@available(iOS 26, *)
struct NativeTabBarBarItems: ToolbarContent {
    let viewModel: NativeTabBarViewModel
    let avatar: UIImage
    /// False where the bar runs along the bottom: the avatar and the bell are in the More tab there.
    let isShown: Bool
    /// Whether they are in the native home's bar. It has no gear, so the picture's menu has
    /// Settings then, and it has a bell of its own, which counts the notifications its own screen lists.
    /// The spinner that says its server is being reached comes before the picture.
    var isInNativeHome = false

    var body: some ToolbarContent {
        if isShown {
            #if !targetEnvironment(macCatalyst)
            if isInNativeHome, #available(iOS 27.0, *) {
                NativeHomeConnectingItem(viewModel: viewModel.nativeHome)
            }
            #endif
            if let profile = viewModel.profileItem {
                NativeTabBarProfileToolbarItem(
                    viewModel: viewModel,
                    profile: profile,
                    avatar: avatar,
                    isInNativeHome: isInNativeHome
                )
            }
            if !isInNativeHome, let notifications = viewModel.notificationsItem {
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
