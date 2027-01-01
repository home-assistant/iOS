import HADashboardUIKit
import SwiftUI

/// The page of a repository, once the Marketplace loaded.
struct MarketplaceRepositoryView<Host: DashboardMarketplaceHost>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var model: DashboardMarketplaceModel<Host>
    @StateObject private var page: MarketplaceRepositoryModel<Host>

    init(model: DashboardMarketplaceModel<Host>, source: MarketplaceRepositorySource) {
        self.model = model
        self._page = StateObject(wrappedValue: MarketplaceRepositoryModel(model: model, source: source))
    }

    private var actions: MarketplaceActions<Host> { page.actions }

    var body: some View {
        content
            .navigationTitle(DashboardMarketplaceStrings.marketplaceName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if page.error == nil, let details = page.shown {
                    ToolbarItem(placement: .primaryAction) {
                        menu(details)
                    }
                }
            }
            .integrationConfirmation($page.question)
            .marketplaceActions(actions)
            .task {
                actions.strings = strings
                actions.onUninstall = { dismiss() }
                await page.load()
            }
            .onChange(of: page.details.flatMap { model.repository(id: $0.id) }) { _ in
                Task { await page.listChanged() }
            }
    }

    @ViewBuilder
    private var content: some View {
        if let error = page.error {
            HAEmptyStateView(icon: .alertCircleOutlineIcon, description: error) {
                Button(strings.commonRetry) {
                    Task { await page.retry() }
                }
                .buttonStyle(.haCompact(.brand, appearance: .filled))
            }
            .padding(DesignSystem.Spaces.three)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .haInsetListPage()
        } else if let details = page.shown {
            repository(details)
        } else {
            DashboardSystemLoadingView(failure: nil)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .haInsetListPage()
        }
    }

    private func repository(_ details: MarketplaceRepositoryDetails) -> some View {
        HAInsetList {
            if let error = page.refreshError {
                Section {
                    MarketplaceNoticeRow(error, kind: .error)
                }
            }
            MarketplaceSummarySection(repository: details.repository, actions: actions)
            MarketplaceStandingSection(details: details, nextStep: page.nextStep, actions: actions)
            MarketplaceCommunitySection(repository: details.repository)
            MarketplaceSignalsSection(details: details)
            let readme = MarketplaceReadme.markdown(of: details)
            if !readme.isEmpty {
                Section {
                    HAMarkdownText(readme)
                        .tint(Color.haPrimary)
                        .padding(.vertical, DesignSystem.Spaces.one)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .refreshable { await page.refresh() }
    }

    private func menu(_ details: MarketplaceRepositoryDetails) -> some View {
        Menu {
            MarketplaceRepositoryMenuItems(
                repository: details.repository,
                actions: actions,
                preReleases: Binding(
                    get: { details.includesPreReleases },
                    set: { page.includePreReleases($0) }
                )
            )
        } label: {
            Label(strings.menu, systemSymbol: .ellipsis)
        }
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    return NavigationStack {
        MarketplaceGate(host: host) { model in
            MarketplaceRepositoryView(model: model, source: .id("garden-irrigation"))
        }
    }
    .marketplaceDestination(host: host)
    .environmentObject(host.context)
}
