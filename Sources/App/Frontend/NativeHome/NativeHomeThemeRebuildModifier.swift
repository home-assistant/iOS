import HADashboardUIKit
import SwiftUI

/// Rebuilds what it wraps when the native home's theme changes: colours resolve through the theme
/// when they are drawn, and what is not drawn again keeps the old one.
///
/// It goes on a page, never around a tab view or whatever else presents a sheet or a cover: a view
/// that is presenting and is rebuilt takes down what it presents, and the profile, where the theme
/// is chosen, is presented that way.
struct NativeHomeThemeRebuildModifier: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel

    func body(content: Content) -> some View {
        content.id(viewModel.themePalette?.id ?? Self.defaultID)
    }

    private static let defaultID = "default"
}

extension View {
    /// Draws what is under it again when the native home's theme changes, when there is a native home.
    @ViewBuilder
    func nativeHomeThemeRebuild(_ viewModel: NativeHomeViewModel?) -> some View {
        if let viewModel {
            modifier(NativeHomeThemeRebuildModifier(viewModel: viewModel))
        } else {
            self
        }
    }
}
