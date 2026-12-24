import Shared
import SwiftUI

/// Loads the user's profile picture as a round bar button image for the bars that show it, and hands its
/// content the picture, or the user's initial until it arrives.
@available(iOS 26, *)
struct NativeTabBarAvatarLoader<Content: View>: View {
    @ObservedObject var viewModel: NativeTabBarViewModel
    /// The bars only show the avatar in a vertical column, so the picture is not fetched until then.
    let isActive: Bool
    @ViewBuilder let content: (UIImage) -> Content

    /// Read for the initial to be drawn again in the colours of a theme, or a mode, that is new.
    // periphery:ignore - reading it is what draws the view again when the palette changes
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    @StateObject private var model = NativeTabBarAvatarModel()
    @State private var avatar: UIImage?

    var body: some View {
        content(avatar ?? image(of: nil))
            .onAppear { follow() }
            .onChange(of: isActive) { follow() }
            .onChange(of: ObjectIdentifier(viewModel.sidebar)) { follow() }
            .onChange(of: viewModel.selection) { model.retryIfMissing() }
            .onReceive(model.$picture) { picture in
                avatar = picture.map { image(of: $0) }
            }
    }

    private func image(of picture: UIImage?) -> UIImage {
        NativeTabBarAvatarImage.circular(
            picture,
            initial: viewModel.profileItem?.title ?? "",
            size: NativeTabBarAvatarImage.barButtonSize,
            tint: drawn(viewModel.pageTint),
            initialColor: drawn(FrontendColors.textPrimaryColor.color)
        )
    }

    /// A colour as it is in the mode the bar is in, for a picture that is drawn once.
    private func drawn(_ color: Color) -> UIColor {
        UIColor(color).resolvedColor(with: UITraitCollection(
            userInterfaceStyle: colorScheme == .dark ? .dark : .light
        ))
    }

    private func follow() {
        model.follow(viewModel.sidebar, isActive: isActive)
    }
}

@available(iOS 26, *)
#Preview {
    NativeTabBarAvatarLoader(viewModel: .preview(), isActive: true) { avatar in
        Image(uiImage: avatar)
    }
}
