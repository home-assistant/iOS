import SwiftUI

/// What everything the native home draws is drawn inside: the dashboard context and the server's
/// theme.
struct NativeHomeSurroundings: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel

    func body(content: Content) -> some View {
        content
            .environmentObject(viewModel.context)
            .modifier(NativeHomeThemeModifier(viewModel: viewModel))
    }
}
