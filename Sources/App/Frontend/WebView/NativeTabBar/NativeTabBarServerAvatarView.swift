import Shared
import SwiftUI

/// The user's picture beside the server's name in the More tab, which follows a picture they change
/// or clear while the tab is up.
@available(iOS 26, *)
struct NativeTabBarServerAvatarView: View {
    let sidebar: MacSidebarViewModel
    let title: String
    let size: CGFloat
    var accentColor: Color = .haPrimary

    @StateObject private var model = NativeTabBarAvatarModel()

    var body: some View {
        MacSidebarAvatarContent(picture: model.picture, title: title, size: size, accentColor: accentColor)
            .onAppear { model.follow(sidebar, isActive: true) }
            .onChange(of: ObjectIdentifier(sidebar)) { model.follow(sidebar, isActive: true) }
    }
}

@available(iOS 26, *)
#Preview {
    NativeTabBarServerAvatarView(sidebar: NativeTabBarViewModel.preview().sidebar, title: "Bruno", size: 28)
}
