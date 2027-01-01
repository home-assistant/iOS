import HADashboardUIKit
import SwiftUI

/// What a repository is: its icon, name and type, what it does, and the categories it is in.
struct MarketplaceSummarySection<Host: DashboardMarketplaceHost>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    let repository: MarketplaceRepository
    let actions: MarketplaceActions<Host>

    /// The categories this app has a name for.
    private var categories: [(slug: String, name: String)] {
        repository.integrationCategories.compactMap { slug in
            strings.integrationCategoryName(slug).map { (slug, $0) }
        }
    }

    var body: some View {
        Section {
            HStack(spacing: DesignSystem.Spaces.two) {
                MarketplaceRepositoryIconView(repository: repository, size: 48)
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                    Text(repository.name)
                        .haFont(.title2.bold())
                        .haTextStyle(.primary)
                        .accessibilityAddTraits(.isHeader)
                    Text(strings.name(of: repository.type))
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, DesignSystem.Spaces.half)
            if !repository.summary.isEmpty {
                Text(repository.summary)
                    .haFont(.body)
                    .haTextStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Each leads to the other integrations of its category.
            ForEach(categories, id: \.slug) { category in
                let filters = MarketplaceFilters(integrationCategories: [category.slug])
                let path = MarketplaceRoute.browse(MarketplaceBrowseLink(filters: filters)).address
                DashboardConfigNavigationRow(path: path, title: category.name) {
                    actions.host.presentUnavailable(path)
                }
            }
        }
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    return HAInsetList {
        MarketplaceSummarySection(
            repository: MarketplaceRepository(
                id: "1", name: "Tide Clock", fullName: "a/b", type: .integration,
                summary: "High and low water at the harbour nearest to you.", availableVersion: "1.4.0"
            ),
            actions: MarketplaceActions(model: DashboardMarketplaceModel(host: host))
        )
    }
}
