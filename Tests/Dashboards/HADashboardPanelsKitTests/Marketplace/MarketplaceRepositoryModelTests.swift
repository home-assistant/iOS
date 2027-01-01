#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What a repository's page reads, a My link to one, and its pre-releases.
@MainActor
struct MarketplaceRepositoryModelTests {
    private let host = DashboardMarketplacePreviewFixtures.host()

    private var server: DashboardMarketplacePreviewServer { host.marketplaceServer }
    private var changes: [MarketplaceServerRequest] { server.requests.filter(\.changesServer) }

    private func page(
        _ source: MarketplaceRepositorySource
    ) async -> MarketplaceRepositoryModel<DashboardPanelsPreviewHost> {
        let model = DashboardMarketplaceModel(host: host)
        await model.reload()
        let page = MarketplaceRepositoryModel(model: model, source: source)
        await page.load()
        return page
    }

    @Test func readsARepositoryWithTheEntriesOfItsIntegration() async {
        let page = await page(.id("solar-forecast"))
        #expect(page.shown?.repository.name == "Solar Forecast Plus")
        #expect(page.entryCount == 2)
        #expect(page.error == nil)
    }

    @Test func aSkippedUpdateIsNoUpdateOnThePage() async {
        let page = await page(.id("garden-irrigation"))
        #expect(page.details?.repository.hasUpdate == true)
        #expect(page.shown?.repository.hasUpdate == false)
        #expect(page.shown?.repository.isUpdateSkipped == true)
    }

    @Test func aRepositoryThatIsNotThereSaysSoAndIsAskedForAgain() async {
        let page = await page(.id("made-up"))
        #expect(page.details == nil)
        #expect(page.error != nil)
        server.repositories.append(DashboardMarketplacePreviewServer.added("nora/made-up", type: .theme))
        server.repositories[server.repositories.count - 1] = server.repositories[server.repositories.count - 1]
            .merging(["id": "made-up"])
        await page.retry()
        #expect(page.details?.id == "made-up")
        #expect(page.error == nil)
    }

    @Test func aLinkOpensWhatIsListedAlready() async {
        let page = await page(.link(fullName: "Oscar-Wren/Bin-Day", type: .integration))
        #expect(page.details?.id == "bin-day")
        #expect(changes.isEmpty)
    }

    @Test func aLinkToSomethingElseAsksBeforeItAddsIt() async {
        let page = await page(.link(fullName: "nora/lamp-card", type: .plugin))
        #expect(page.details == nil)
        #expect(page.error != nil)
        #expect(changes.isEmpty)
        await page.question?.action()
        #expect(changes == [.add(address: "nora/lamp-card", type: .plugin)])
        #expect(page.details?.repository.fullName == "nora/lamp-card")
    }

    @Test func aLinkNeedsGitHubBeforeItAdds() async {
        server.info = server.info.merging(["github_connected": false])
        let page = await page(.link(fullName: "nora/lamp-card", type: .plugin))
        #expect(page.question == nil)
        #expect(page.actions.gitHub.flow == .resume(type: .configFlow, flowId: "github", handler: "marketplace"))
    }

    @Test func preReleasesAreAskedAboutBeforeTheyCount() async {
        let page = await page(.id("energy-flow"))
        page.includePreReleases(true)
        #expect(page.details?.includesPreReleases == false)
        await page.question?.action()
        #expect(page.details?.includesPreReleases == true)
        #expect(changes == [.setPreReleases(id: "energy-flow", isIncluded: true)])
    }

    @Test func preReleasesThatCouldNotBeSetGoBack() async {
        server.failures = [(
            .setPreReleases(id: "energy-flow", isIncluded: true),
            MarketplaceServerError(message: "No")
        )]
        let page = await page(.id("energy-flow"))
        await page.setPreReleases(true)
        #expect(page.details?.includesPreReleases == false)
        #expect(page.actions.notice?.text == "No")
    }
}
#endif
