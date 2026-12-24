import Shared
import SwiftUI

/// Puts the banner that says the server is out of reach above the app's own pages, their bars
/// included, for as long as it is.
struct NativeHomeConnectionBannerModifier: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel
    /// The experiment's configuration: the app's, or one a test hands in.
    @ObservedObject var configuration = NativeHomeConfiguration.shared

    private var isDisconnected: Bool {
        configuration.disconnectedStyle == .banner && viewModel.connectionStatus == .disconnected
    }

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .top, spacing: 0) {
                if isDisconnected {
                    NativeHomeConnectionBanner(serverName: viewModel.server.info.name) {
                        Task {
                            await viewModel.reconnect()
                        }
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(DesignSystem.Animation.default, value: isDisconnected)
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .navigationTitle("Home")
    }
    .modifier(NativeHomeConnectionBannerModifier(viewModel: NativeHomeViewModel(server: ServerFixture.standard)))
}
