import Foundation
import HADashboardUIKit

/// What a tab of the Marketplace shows of the repositories it has, and what it can be narrowed down to.
struct MarketplaceShownList: Equatable {
    /// What it is made of. The catalog has thousands of repositories, so it is made again only when one of
    /// these changes, and away from the main thread.
    struct Request: Equatable {
        let tab: MarketplaceTab
        let arrangement: MarketplaceListArrangement
        /// How often the repositories changed (``DashboardMarketplaceModel/revision``).
        let revision: Int
        /// The words it is named with, whose names of the filters can come after the list did.
        let words: ObjectIdentifier
    }

    let tab: MarketplaceTab
    let sections: [MarketplaceListSection]
    let categories: [MarketplaceCategoryOption]
    let connectivity: [MarketplaceConnectivityOption]
    /// The few the Discover tab starts with.
    let picks: [MarketplaceDiscoverSection: [MarketplaceRepository]]

    var count: Int {
        sections.reduce(0) { $0 + $1.repositories.count }
    }

    /// The repositories under the headings, narrowed by the filters the tab can use.
    init(_ request: Request, of all: [MarketplaceRepository], words: MarketplaceListWords) {
        let repositories = request.tab.repositories(of: all)
        let categories = MarketplaceCategoryOption.options(in: repositories, words: words)
        let connectivity = MarketplaceConnectivityOption.options(in: repositories, words: words)
        var arrangement = request.arrangement
        arrangement.filters = arrangement.filters.ofTab(
            request.tab,
            integrationCategories: categories.map(\.slug),
            connectivity: connectivity.map(\.slug)
        )
        self.tab = request.tab
        self.sections = request.tab == .discover ? [] : arrangement.sections(of: repositories, words: words)
        self.picks = request.tab != .discover ? [:] : Dictionary(
            uniqueKeysWithValues: MarketplaceDiscoverSection.allCases.map { ($0, $0.repositories(of: repositories)) }
        )
        self.categories = categories
        self.connectivity = connectivity
    }

    static func make(
        _ request: Request,
        of repositories: [MarketplaceRepository],
        words: MarketplaceListWords
    ) async -> MarketplaceShownList {
        await Task.detached(priority: .userInitiated) {
            MarketplaceShownList(request, of: repositories, words: words)
        }.value
    }
}
