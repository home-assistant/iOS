// swiftformat:disable hoistAwait hoistTry
#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// When deleting an integration's last config entry offers to uninstall it.
@MainActor
struct MarketplaceUninstallOfferModelTests {
    private let host = DashboardMarketplacePreviewFixtures.host()
    private let strings = DashboardMarketplaceStrings()
    private let domain = "solar_forecast_plus"

    private var server: DashboardMarketplacePreviewServer { host.marketplaceServer }

    private func offer(on host: DashboardPanelsPreviewHost) async
        -> MarketplaceUninstallOfferModel<DashboardPanelsPreviewHost> {
        let model = MarketplaceUninstallOfferModel(host: host)
        await model.offer(domain: domain, strings: strings)
        return model
    }

    @Test func theLastEntryOffersToUninstall() async {
        server.entries.removeAll { $0.domain == domain }
        let model = await offer(on: host)
        #expect(model.question?.title.contains("Solar Forecast Plus") == true)
        #expect(!server.requests.contains { $0.changesServer })
        await model.question?.action()
        #expect(server.requests.last == .uninstall(id: "solar-forecast"))
        #expect(model.error == nil)
    }

    @Test func anEntryThatIsLeftOffersNothing() async {
        #expect(await offer(on: host).question == nil)
        #expect(server.requests.isEmpty)
    }

    @Test func aServerWithoutTheMarketplaceIsNotAsked() async {
        let host = DashboardMarketplacePreviewFixtures.host(runsMarketplace: false)
        host.marketplaceServer.entries = []
        #expect(await offer(on: host).question == nil)
        #expect(host.marketplaceServer.requests.isEmpty)
    }

    @Test func whatGoesWrongIsToldOnlyOnceUninstallingWasAsked() async {
        server.entries = []
        server.failures = [(.repositories, MarketplaceServerError(message: "No"))]
        let silent = await offer(on: host)
        #expect(silent.question == nil && silent.error == nil)
        server.failures = [(.uninstall(id: "solar-forecast"), MarketplaceServerError(message: "In use"))]
        let model = await offer(on: host)
        await model.question?.action()
        #expect(model.error == "In use")
    }
}
#endif
