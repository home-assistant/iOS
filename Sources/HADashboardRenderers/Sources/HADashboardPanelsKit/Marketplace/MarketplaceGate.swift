import HADashboardUIKit
import SwiftUI

/// Shows a page of the Marketplace once there is one to show: its integration runs, its
/// information loaded and its warning was accepted. Until then it says what is in the way, as the
/// frontend's panel does around its pages (`ha-panel-marketplace`).
struct MarketplaceGate<Host: DashboardMarketplaceHost, Page: View>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.isPresented) private var isPresented
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @StateObject private var model: DashboardMarketplaceModel<Host>
    @State private var path: String?
    private let page: (DashboardMarketplaceModel<Host>) -> Page

    init(host: Host, @ViewBuilder page: @escaping (DashboardMarketplaceModel<Host>) -> Page) {
        self.host = host
        self.page = page
        self._model = StateObject(wrappedValue: DashboardMarketplaceModel.shared(for: host))
    }

    var body: some View {
        content
            // Behind the page, which can change without this starting over.
            .background {
                Color.clear
                    .task { await model.listen() }
            }
    }

    /// What was read stays up while the entry reloads, as in the frontend: connecting GitHub reloads it, and the
    /// sheet that asked for it would be closed with its page. A command sent meanwhile is told apart by its
    /// error (`not_loaded`).
    @ViewBuilder
    private var content: some View {
        if host.runsMarketplace, !model.standing.isRemoved, model.standing.problem == nil,
           let info = model.info, model.repositories != nil {
            if info.isWarningAccepted {
                page(model)
            } else {
                titled(MarketplaceWarningView(onGoBack: goBack, onAccept: model.acceptWarning))
            }
        } else {
            titled(obstacle.haInsetListPage())
        }
    }

    private func titled(_ view: some View) -> some View {
        view
            .navigationTitle(DashboardMarketplaceStrings.marketplaceName)
            .navigationBarTitleDisplayMode(.inline)
            .integrationPush($path) { path in
                host.presentUnavailable(path)
            }
    }

    @ViewBuilder
    private var obstacle: some View {
        if !host.runsMarketplace || model.standing.isRemoved {
            message(strings.notLoaded)
        } else if let problem = model.standing.problem {
            message(text(of: problem)) {
                Button(strings.entryOpenIntegration) {
                    path = "/config/integrations/integration/\(MarketplaceEntryStanding.domain)"
                }
                .buttonStyle(.haCompact(.brand, appearance: .filled))
            }
        } else if let error = model.error {
            message(strings.loadFailed(strings.text(of: error))) {
                Button(strings.commonRetry) {
                    Task { await model.reload() }
                }
                .buttonStyle(.haCompact(.brand, appearance: .filled))
            }
        } else {
            VStack(spacing: DesignSystem.Spaces.two) {
                DashboardSystemLoadingView(failure: nil)
                    .fixedSize(horizontal: false, vertical: true)
                if model.standing.isRetrying {
                    Text(strings.entryRetrying)
                        .haFont(.body)
                        .haTextStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(DesignSystem.Spaces.three)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func message(_ text: String) -> some View {
        message(text) { EmptyView() }
    }

    private func message(_ text: String, @ViewBuilder actions: () -> some View) -> some View {
        HAEmptyStateView(icon: .storeIcon, description: text, actions: actions)
            .padding(DesignSystem.Spaces.three)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func text(of problem: MarketplaceEntryProblem) -> String {
        switch problem {
        case .removed: strings.notLoaded
        case .disabled: strings.entryDisabled
        case let .failed(reason): reason.map(strings.entryFailedReason) ?? strings.entryFailed
        }
    }

    private func goBack() {
        if isPresented {
            dismiss()
        } else {
            host.context.perform(.navigate(path: "/"))
        }
    }
}

#Preview("Not loaded") {
    let host = DashboardMarketplacePreviewFixtures.host(runsMarketplace: false)
    return NavigationStack {
        MarketplaceGate(host: host) { _ in
            Text(verbatim: "Page")
        }
    }
    .environmentObject(host.context)
}
