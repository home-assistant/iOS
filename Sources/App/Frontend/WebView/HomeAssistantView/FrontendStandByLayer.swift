import Shared
import SwiftUI

struct FrontendStandByLayer: View {
    @ObservedObject var viewModel: HomeAssistantViewModel
    @Environment(\.serverSelectionNamespace) private var serverSelectionNamespace

    var body: some View {
        if viewModel.isStandByViewVisible {
            // Keep the normal loader mounted so the recovery controls never restart their timers.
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
            .overlay {
                if let preview = viewModel.overlayState.dashboardPreview,
                   viewModel.overlayState.emptyState == nil, viewModel.overlayState.connectionState != .authInvalid {
                    DashboardPreviewView(
                        preview: preview,
                        deadline: viewModel.dashboardPreviewDeadline,
                        dismiss: viewModel.overlayState.resetDashboard
                    )
                    .transition(.identity)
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
    FrontendStandByLayer(viewModel: HomeAssistantViewModel(server: ServerFixture.standard))
}
#endif
