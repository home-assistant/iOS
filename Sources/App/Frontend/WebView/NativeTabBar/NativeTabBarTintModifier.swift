import Shared
import SwiftUI

/// Tints the tabs and their bar, again when the native home's theme changes. The tab view itself is
/// never rebuilt for a theme: it is what presents the open page, which would go down with it.
@available(iOS 26, *)
struct NativeTabBarTintModifier: ViewModifier {
    @ObservedObject var viewModel: NativeTabBarViewModel
    @ObservedObject var nativeHome: NativeHomeViewModel

    func body(content: Content) -> some View {
        content.modifier(Tint(
            isNativeHome: viewModel.isNativeHome,
            accentColor: viewModel.accentColor,
            themeID: nativeHome.themePalette?.id
        ))
    }

    /// The tint, made once for what it depends on. A color of the theme's is another one each time
    /// it is asked for, and another tint has every text of every page drawn again: the models change
    /// each time the app moves, as a swipe between a dashboard's views does.
    private struct Tint: ViewModifier {
        let isNativeHome: Bool
        let accentColor: Color
        /// The theme the native home's color is resolved in.
        // periphery:ignore - another one is what has the tint made again
        let themeID: String?

        func body(content: Content) -> some View {
            content
                // What the bar and the pages' own controls are tinted with. The native home's follow
                // the theme it draws in, not the one the web frontend last reported.
                .tint(isNativeHome ? .haPrimary : accentColor)
                .haSystemSpinners()
        }
    }
}
