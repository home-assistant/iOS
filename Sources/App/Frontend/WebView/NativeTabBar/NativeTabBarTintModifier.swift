import Shared
import SwiftUI

/// Tints the tabs and their bar, again when the native home's theme changes. The tab view itself is
/// never rebuilt for a theme: it is what presents the open page, which would go down with it.
@available(iOS 26, *)
struct NativeTabBarTintModifier: ViewModifier {
    @ObservedObject var viewModel: NativeTabBarViewModel
    @ObservedObject var nativeHome: NativeHomeViewModel

    func body(content: Content) -> some View {
        content
            .tint(viewModel.pageTint)
            .haSystemSpinners()
    }
}
