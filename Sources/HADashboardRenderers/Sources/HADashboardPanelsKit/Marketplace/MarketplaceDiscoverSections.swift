import HADashboardUIKit
import SwiftUI

/// The Discover tab: what the Marketplace is, and a few repositories to start with
/// (`ha-marketplace-discover`).
struct MarketplaceDiscoverSections<Host: DashboardMarketplaceHost>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    let picks: [MarketplaceDiscoverSection: [MarketplaceRepository]]
    let actions: MarketplaceActions<Host>
    /// Browses everything the way a section picked from it.
    let onSeeAll: (MarketplaceBrowseLink) -> Void

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(strings.discoverTitle)
                    .haFont(.title3.weight(.semibold))
                    .haTextStyle(.primary)
                Text(strings.discoverIntro)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        ForEach(MarketplaceDiscoverSection.allCases) { section in
            Section {
                ForEach(picks[section] ?? []) { repository in
                    MarketplaceRepositoryListRow(repository: repository, actions: actions)
                }
            } header: {
                MarketplaceListHeader(title: strings.title(of: section), action: strings.discoverSeeAll) {
                    onSeeAll(section.browseLink)
                }
            }
        }
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    return HAInsetList {
        MarketplaceDiscoverSections(
            picks: [.popular: MarketplaceRepository.list(from: .array(DashboardMarketplacePreviewServer.repositories))],
            actions: MarketplaceActions(model: DashboardMarketplaceModel(host: host))
        ) { _ in }
    }
}
