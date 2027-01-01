// swiftformat:disable hoistAwait hoistTry
#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What the Marketplace's pages share: how it is read, what counts as wrong, and the warning.
@MainActor
struct DashboardMarketplaceModelTests {
    private let host = DashboardMarketplacePreviewFixtures.host()

    @Test func readsTheInformationAndTheListWithTheSkippedUpdates() async {
        let model = DashboardMarketplaceModel(host: host)
        #expect(!model.isLoaded)
        await model.reload()
        #expect(model.isLoaded)
        #expect(model.types == [.integration, .plugin, .template, .theme])
        #expect(model.repository(id: "solar-forecast")?.status == .pendingUpgrade)
        #expect(model.repository(id: "garden-irrigation")?.status == .installed)
        #expect(model.repository(id: "garden-irrigation")?.isUpdateSkipped == true)
        #expect(host.marketplaceServer.requests.filter(\.changesServer).isEmpty)
    }

    @Test func whatGoesWrongIsToldOnlyWhileThereIsNothingToShow() async {
        let model = DashboardMarketplaceModel(host: host)
        let failure = MarketplaceServerError(message: "No")
        host.marketplaceServer.failures = [(.repositories, failure)]
        await model.reload()
        #expect(model.error == failure)
        host.marketplaceServer.failures = []
        await model.reload()
        #expect(model.error == nil)
        host.marketplaceServer.failures = [(.repositories, failure)]
        await model.reload()
        #expect(model.error == nil)
        #expect(model.repositories?.isEmpty == false)
    }

    @Test func anIntegrationThatIsNotLoadedYetIsWaitedFor() async {
        let model = DashboardMarketplaceModel(host: host)
        host.marketplaceServer.failures = [
            (.info, MarketplaceServerError(code: .notLoaded, message: "Not loaded")),
        ]
        await model.reload()
        #expect(model.error == nil)
        #expect(!model.isLoaded)
    }

    @Test func theWarningIsAcceptedOnTheServer() async {
        host.marketplaceServer.info = host.marketplaceServer.info.merging(["warning_accepted": false])
        let model = DashboardMarketplaceModel(host: host)
        await model.reload()
        #expect(model.info?.isWarningAccepted == false)
        #expect(await model.acceptWarning() == nil)
        #expect(model.info?.isWarningAccepted == true)
    }

    @Test func aChangeReadsTheListAgain() async {
        let model = DashboardMarketplaceModel(host: host)
        await model.reload()
        #expect(model.repository(id: "bin-day")?.isNew == true)
        _ = await model.change(.dismissNewRepository(id: "bin-day"))
        #expect(model.repository(id: "bin-day")?.isNew == false)
        #expect(host.marketplaceServer.requests.suffix(2) == [.dismissNewRepository(id: "bin-day"), .repositories])
    }

    @Test func thePagesOfAHostShareItsModel() {
        let model = DashboardMarketplaceModel.shared(for: host)
        #expect(DashboardMarketplaceModel.shared(for: host) === model)
        #expect(DashboardMarketplaceModel.shared(for: DashboardMarketplacePreviewFixtures.host()) !== model)
    }
}
#endif
