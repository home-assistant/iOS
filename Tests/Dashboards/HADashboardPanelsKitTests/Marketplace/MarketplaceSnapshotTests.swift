#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing

/// Draws the Marketplace's pages on the fixture host, in light and dark. Recorded as the other
/// pages are: on an iPhone 17 simulator running iOS 27.0.
@Suite(.serialized)
@MainActor
struct MarketplaceSnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    private func assert(
        _ route: MarketplaceRoute,
        host: DashboardPanelsPreviewHost? = nil,
        named name: String,
        height: CGFloat = 874
    ) async {
        let host = host ?? DashboardMarketplacePreviewFixtures.host()
        await IntegrationsSnapshot.assert(
            NavigationStack {
                MarketplaceRouteView(route: route, host: host)
            }
            .marketplaceDestination(host: host)
            .environment(\.dashboardMarketplaceStrings, DashboardMarketplacePreviewFixtures.strings)
            .environmentObject(host.context),
            suite: "MarketplaceSnapshotTests",
            named: name,
            size: CGSize(width: 402, height: height)
        )
    }

    private func host(info: [String: HADashboardValue]) -> DashboardPanelsPreviewHost {
        let host = DashboardMarketplacePreviewFixtures.host()
        host.marketplaceServer.info = host.marketplaceServer.info.merging(info)
        return host
    }

    // MARK: Before there is anything to show

    @Test func warning() async {
        await assert(.discover, host: host(info: ["warning_accepted": false]), named: "warning", height: 1300)
    }

    @Test func serverWithoutTheMarketplace() async {
        let host = DashboardMarketplacePreviewFixtures.host(runsMarketplace: false)
        await assert(.discover, host: host, named: "not-loaded")
    }

    @Test func integrationThatFailed() async {
        let host = DashboardMarketplacePreviewFixtures.host()
        host.marketplaceServer.entryMessages = [
            DashboardMarketplacePreviewServer.entryMessage(state: "setup_error", reason: "Could not reach GitHub"),
        ]
        await assert(.discover, host: host, named: "entry-failed")
    }

    @Test func listThatCouldNotBeRead() async {
        let host = DashboardMarketplacePreviewFixtures.host()
        host.marketplaceServer.failures = [(.repositories, MarketplaceServerError(message: "Storage is damaged"))]
        await assert(.discover, host: host, named: "load-failed")
    }

    // MARK: The dashboard

    @Test func discover() async {
        await assert(.discover, named: "discover", height: 1900)
    }

    @Test func browse() async {
        await assert(.browse(nil), named: "browse", height: 1900)
    }

    @Test func browseByTypeAndStars() async {
        await assert(
            .browse(MarketplaceBrowseLink(
                filters: MarketplaceFilters(types: [.integration, .plugin]),
                sort: MarketplaceSort(.stars, isDescending: true),
                grouping: .type
            )),
            named: "browse-by-type",
            height: 1500
        )
    }

    @Test func browseThatFindsNothing() async {
        await assert(.browse(MarketplaceBrowseLink(search: "lawnmower")), named: "browse-nothing")
    }

    @Test func installed() async {
        await assert(.installed(nil), named: "installed", height: 1300)
    }

    // MARK: A repository

    @Test func repositoryWithAnUpdate() async {
        await assert(.repository(id: "solar-forecast"), named: "repository-update", height: 1900)
    }

    @Test func repositoryWaitingForARestart() async {
        await assert(.repository(id: "tide-clock"), named: "repository-restart", height: 1200)
    }

    @Test func repositoryWithASkippedUpdate() async {
        await assert(.repository(id: "garden-irrigation"), named: "repository-skipped", height: 1200)
    }

    @Test func repositoryToInstall() async {
        await assert(.repository(id: "energy-flow"), named: "repository-available", height: 1200)
    }

    @Test func repositoryOfACardWhoseResourceIsWrittenByHand() async {
        await assert(
            .repository(id: "compact-climate"),
            host: host(info: ["lovelace_mode": "yaml"]),
            named: "repository-manual-resource",
            height: 1300
        )
    }

    @Test func repositoryThatNeedsANewerServer() async {
        await assert(.repository(id: "weather-radar"), named: "repository-blocked", height: 1300)
    }

    @Test func repositoryThatDoesNotExist() async {
        await assert(.repository(id: "made-up"), named: "repository-failed")
    }

    // MARK: Custom repositories

    @Test func customRepositories() async {
        await assert(.customRepositories, named: "custom-repositories", height: 500)
    }

    @Test func noCustomRepositories() async {
        let host = DashboardMarketplacePreviewFixtures.host()
        host.marketplaceServer.repositories.removeAll { $0["custom"]?.boolValue == true }
        await assert(.customRepositories, host: host, named: "custom-repositories-none", height: 500)
    }
}
#endif
