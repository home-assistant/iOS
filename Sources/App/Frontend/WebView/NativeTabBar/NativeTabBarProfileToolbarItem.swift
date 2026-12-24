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
        // The picture stays in the bar for as long as anything does, where the bar puts away
        // what it has no room for.
        #if targetEnvironment(macCatalyst)
        item
        #else
        if #available(iOS 27.0, *) {
            item
                .visibilityPriority(.high)
        } else {
            item
        }
        #endif
        ToolbarSpacer(.fixed, placement: .topBarTrailing)
    }

    private var item: some ToolbarContent {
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
    }

    /// The picture as the button's label.
    ///
    /// The bar sizes a button's container from its label: a glyph's width plus the same margin on
    /// each side, which is a circle for a glyph and a capsule for anything wider. The picture is
    /// wider than a glyph, so it is laid out as one and drawn at its own size over that room. It is
    /// the image itself and not a `Label`, whose icon the bar would redraw to fit.
    private func avatarLabel(_ title: String) -> some View {
        Image(uiImage: avatar)
            .renderingMode(.original)
            .frame(width: Self.glyphSize, height: Self.glyphSize)
            .accessibilityLabel(title)
    }

    /// The room the bar gives a glyph in a button.
    private static let glyphSize: CGFloat = 28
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
