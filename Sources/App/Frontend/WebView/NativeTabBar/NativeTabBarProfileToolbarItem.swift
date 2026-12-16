import SFSafeSymbols
import Shared
import SwiftUI

/// The user's avatar in a tab's bar: the server picker when there are several servers, otherwise Profile.
/// Where it is also the way to Settings, it is a menu whatever the number of servers.
@available(iOS 26, *)
struct NativeTabBarProfileToolbarItem: ToolbarContent {
    let viewModel: NativeTabBarViewModel
    let profile: MacSidebarItem
    let avatar: UIImage
    /// Whether it is in the native home's bar, which has no gear of its own: its menu has Settings then.
    var isInNativeHome = false

    var body: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            // A round picture in a round container, not the capsule a wider label is given.
            if viewModel.hasMultipleServers || isInNativeHome {
                Menu {
                    NativeTabBarProfileMenuItems(viewModel: viewModel, profile: profile, isInNativeHome: isInNativeHome)
                } label: {
                    avatarLabel(viewModel.hasMultipleServers ? viewModel.sidebar.server.info.name : profile.title)
                }
                .buttonBorderShape(.circle)
            } else {
                Button {
                    viewModel.open(profile)
                } label: {
                    avatarLabel(profile.title)
                }
                .buttonBorderShape(.circle)
            }
        }
        ToolbarSpacer(.fixed, placement: .topBarTrailing)
    }

    private func avatarLabel(_ title: String) -> some View {
        Label {
            Text(title)
        } icon: {
            Image(uiImage: avatar)
                .renderingMode(.original)
        }
    }
}

@available(iOS 26, *)
#Preview {
    let viewModel = NativeTabBarViewModel.preview()
    NavigationStack {
        Color.clear
            .toolbar {
                if let profile = viewModel.profileItem {
                    NativeTabBarProfileToolbarItem(
                        viewModel: viewModel,
                        profile: profile,
                        avatar: NativeTabBarAvatarImage.circular(nil, initial: profile.title, size: 24)
                    )
                }
            }
    }
}
