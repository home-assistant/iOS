import HADashboardUIKit
import SwiftUI

/// Puts the native home's theme in the environment of what it wraps, following it as it changes.
/// At the root it also decides whether that is drawn light or dark.
struct NativeHomeThemeModifier: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel
    var isRoot = false

    func body(content: Content) -> some View {
        if isRoot {
            content
                .environment(\.haThemePalette, viewModel.themePalette)
                .preferredColorScheme(viewModel.themeColorScheme)
        } else {
            content.environment(\.haThemePalette, viewModel.themePalette)
        }
    }
}

extension View {
    /// Draws what is under it in the native home's theme, when there is a native home.
    @ViewBuilder
    func nativeHomeTheme(_ viewModel: NativeHomeViewModel?) -> some View {
        if let viewModel {
            modifier(NativeHomeThemeModifier(viewModel: viewModel, isRoot: true))
        } else {
            self
        }
    }
}
