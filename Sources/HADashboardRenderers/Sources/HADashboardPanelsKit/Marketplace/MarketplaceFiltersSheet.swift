import HADashboardUIKit
import SwiftUI

/// Narrows a tab's list down, as the filter pane of the frontend's table does: what is picked
/// counts at once.
struct MarketplaceFiltersSheet: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Binding var filters: MarketplaceFilters
    let tab: MarketplaceTab
    /// The types this server can install.
    let types: [MarketplaceRepositoryType]
    let categories: [MarketplaceCategoryOption]
    let connectivity: [MarketplaceConnectivityOption]

    var body: some View {
        NavigationStack {
            HAInsetList {
                MarketplaceFilterSection(
                    title: strings.filtersStatus,
                    options: tab.statuses.map { .init(id: $0, name: strings.name(of: $0)) },
                    selection: $filters.statuses
                )
                MarketplaceFilterSection(
                    title: strings.filtersType,
                    options: types.map { .init(id: $0, name: strings.name(of: $0)) },
                    selection: $filters.types
                )
                MarketplaceFilterSection(
                    title: strings.filtersSource,
                    options: MarketplaceSource.allCases.map { .init(id: $0, name: strings.name(of: $0)) },
                    selection: $filters.sources
                )
                if !categories.isEmpty {
                    MarketplaceFilterSection(
                        title: strings.filtersIntegrationCategory,
                        options: categories.map { .init(id: $0.slug, name: $0.name, isPart: $0.isSubcategory) },
                        selection: $filters.integrationCategories
                    )
                }
                if !connectivity.isEmpty {
                    MarketplaceFilterSection(
                        title: strings.filtersConnectivity,
                        options: connectivity.map { .init(id: $0.slug, name: $0.name) },
                        selection: $filters.connectivity
                    )
                }
            }
            .navigationTitle(strings.filters)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(strings.clearFilter) {
                        filters = MarketplaceFilters()
                    }
                    .disabled(filters.isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    Color.clear.sheet(isPresented: .constant(true)) {
        MarketplaceFiltersSheet(
            filters: .constant(MarketplaceFilters(statuses: [.new])),
            tab: .browse,
            types: [.integration, .plugin],
            categories: [
                MarketplaceCategoryOption(slug: "energy", name: "Energy"),
                MarketplaceCategoryOption(slug: "energy.solar", name: "Solar"),
            ],
            connectivity: [MarketplaceConnectivityOption(slug: "zigbee", name: "Zigbee")]
        )
    }
}
