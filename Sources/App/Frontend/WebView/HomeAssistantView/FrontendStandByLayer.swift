import Shared
import SwiftUI

/// Keeps the same loader lifecycle for both the saved values and the normal connection screen.
struct FrontendStandByLayer: View {
    @ObservedObject var viewModel: HomeAssistantViewModel
    /// Owned by `ConditionalContainerView`, which presents the picker the stand-by view zooms into.
    @Environment(\.serverSelectionNamespace) private var serverSelectionNamespace

    var body: some View {
        if viewModel.isStandByViewVisible {
            GeometryReader { proxy in
                let insets = proxy.safeAreaInsets
                let viewport = CGSize(
                    width: proxy.size.width + insets.leading + insets.trailing,
                    height: proxy.size.height + insets.bottom +
                        (viewModel.webViewIgnoredSafeAreaEdges.contains(.top) ? insets.top : 0)
                )
                let fits = viewModel.overlayState.dashboardImage.map {
                    OfflineDashboardView.matches($0.size, viewport: viewport)
                } ?? true
                if fits, let entry = viewModel.overlayState.offlineDashboard,
                   viewModel.overlayState.connectionState != .authInvalid,
                   (viewModel.overlayState.emptyState?.style ?? .disconnected) == .disconnected {
                    OfflineDashboardView(
                        entry: entry,
                        preview: viewModel.overlayState.dashboardImage,
                        previewEdges: viewModel.webViewIgnoredSafeAreaEdges,
                        retry: viewModel.displayedEmptyState?.retryAction
                    ) {
                        viewModel.overlayState.resetDashboard()
                    }
                    .onAppear { LaunchSplashOverlayState.shared.fadeOut() }
                } else {
                    HomeAssistantStandByView(
                        server: viewModel.server,
                        emptyState: viewModel.displayedEmptyState,
                        isLoading: viewModel.overlayState.isLoading,
                        serverSelectionNamespace: serverSelectionNamespace,
                        onSelectServerTapped: viewModel.presentServerSelection,
                        onSelectServer: viewModel.activate(server:),
                        onGestureAction: { action in
                            viewModel.webViewController?.webViewGestureHandler.handleGestureAction(action)
                        },
                        onLogoDismiss: viewModel.forceDismissStandByView,
                        onCleanCacheAndReload: viewModel.cleanCacheAndReload
                    )
                }
            }
            .transition(.opacity)
            .opacity(viewModel.standByOpacity)
            .allowsHitTesting(viewModel.standByOpacity > 0)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(AccessibilityIdentifier.frontendStandBy.rawValue)
        }
    }
}

#if DEBUG
#Preview {
    let model = HomeAssistantViewModel(server: ServerFixture.standard)
    model.overlayState.offlineDashboard = .example
    return FrontendStandByLayer(viewModel: model)
}
#endif
