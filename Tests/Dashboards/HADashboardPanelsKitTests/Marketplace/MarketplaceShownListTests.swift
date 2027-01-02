@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What a tab of the Marketplace shows, made away from the page.
@MainActor
struct MarketplaceShownListTests {
    private let words = MarketplaceListWords(
        type: { $0.rawValue },
        integrationCategory: { ["energy": "Energy"][$0] },
        connectivity: { ["cloud": "Cloud"][$0] }
    )
    private let repositories = [
        MarketplaceRepository(
            id: "1", name: "Solar", fullName: "a/solar", type: .integration, status: .installed, isInstalled: true,
            integrationCategories: ["energy"], stars: 2
        ),
        MarketplaceRepository(
            id: "2", name: "Radar", fullName: "a/radar", type: .integration, connectivity: ["cloud"], stars: 5
        ),
    ]

    private func list(
        _ tab: MarketplaceTab,
        _ arrangement: MarketplaceListArrangement = MarketplaceListArrangement()
    ) async -> MarketplaceShownList {
        await .make(
            .init(tab: tab, arrangement: arrangement, revision: 1, words: ObjectIdentifier(Self.self)),
            of: repositories,
            words: words
        )
    }

    @Test func aTabHasItsRepositoriesAndWhatTheyCanBeNarrowedDownTo() async {
        let browse = await list(.browse)
        #expect(browse.sections.flatMap(\.repositories).map(\.id) == ["1", "2"])
        #expect(browse.count == 2)
        #expect(browse.categories.map(\.slug) == ["energy"])
        #expect(browse.connectivity.map(\.slug) == ["cloud"])
        #expect(browse.picks.isEmpty)

        let installed = await list(.installed)
        #expect(installed.sections.flatMap(\.repositories).map(\.id) == ["1"])
        #expect(installed.connectivity.isEmpty)
    }

    @Test func aFilterTheTabHasNothingOfDoesNotEmptyIt() async {
        let filters = MarketplaceFilters(connectivity: ["cloud"])
        let browse = await list(.browse, MarketplaceListArrangement(filters: filters))
        #expect(browse.sections.flatMap(\.repositories).map(\.id) == ["2"])
        let installed = await list(.installed, MarketplaceListArrangement(filters: filters))
        #expect(installed.count == 1)
    }

    @Test func discoverHasItsPicksAndNoList() async {
        let discover = await list(.discover)
        #expect(discover.sections.isEmpty)
        #expect(discover.picks[.popular]?.map(\.id) == ["2", "1"])
    }

    @Test func theRevisionCountsTheChangesOfTheList() async {
        let model = DashboardMarketplaceModel(host: DashboardMarketplacePreviewFixtures.host())
        #expect(model.revision == 0)
        await model.reload()
        let revision = model.revision
        #expect(revision > 0)
        await model.reload()
        #expect(model.revision == revision)
    }
}
