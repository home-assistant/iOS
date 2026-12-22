import HADashboardUIKit
import SwiftUI

/// Puts the native home's theme in the environment of what it wraps, following it as it changes.
///
/// At the root it also rebuilds what it wraps when the theme changes: colours resolve through
/// the theme when they are drawn, and what is not drawn again keeps the old one.
struct NativeHomeThemeModifier: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel
    var isRoot = false

    func body(content: Content) -> some View {
        if isRoot {
            content
                .environment(\.haThemePalette, viewModel.themePalette)
                .id(viewModel.themePalette?.id ?? Self.defaultID)
                .preferredColorScheme(viewModel.themeColorScheme)
        } else {
            content.environment(\.haThemePalette, viewModel.themePalette)
        }
    }

    private static let defaultID = "default"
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
