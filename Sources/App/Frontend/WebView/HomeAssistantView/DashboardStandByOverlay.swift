import SFSafeSymbols
import Shared
import SwiftUI

/// The snapshot itself is pinned to the web view. Only the label and tap target live in SwiftUI.
struct DashboardStandByOverlay: View {
    @ObservedObject var viewModel: HomeAssistantViewModel

    var body: some View {
        if viewModel.showsDashboardPreview, let preview = viewModel.overlayState.dashboardPreview {
            Color.clear
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { viewModel.overlayState.dashboardPreview = nil }
                .overlay(alignment: .top) {
                    Button {
                        viewModel.overlayState.dashboardPreview = nil
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemSymbol: .clock)
                            Text(L10n.LocalDashboard.preview)
                            Text(preview.date, format: .dateTime.month(.abbreviated).day().hour().minute())
                            Image(systemSymbol: .xmarkCircleFill)
                        }
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.regularMaterial, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(Text(L10n.LocalDashboard.close))
                    .padding(.top, 4)
                }
        }
    }

    static var placeholder: some View {
        ZStack(alignment: .top) {
            Color(uiColor: .systemGroupedBackground).ignoresSafeArea()
            Image("dashboard-placeholder")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 480)
                .padding(.horizontal, 20)
                .padding(.top, 10)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview {
    let state = WebFrontendOverlayState()
    let model = HomeAssistantViewModel(server: ServerFixture.standard, overlayState: state)
    DashboardStandByOverlay(viewModel: model)
        .onAppear { state.dashboardPreview = (UIImage(), Date()) }
}
