#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing

/// Draws the Marketplace's sheets as pages of their own, in light and dark. Recorded as the other
/// pages are: on an iPhone 17 simulator running iOS 27.0.
@Suite(.serialized)
@MainActor
struct MarketplaceSheetsSnapshotTests {
    private let host = DashboardMarketplacePreviewFixtures.host()
    private let model: DashboardMarketplaceModel<DashboardPanelsPreviewHost>

    init() {
        IntegrationsSnapshot.setUp()
        self.model = DashboardMarketplaceModel(host: host)
    }

    private func assert(_ sheet: some View, named name: String, height: CGFloat = 700) async {
        await IntegrationsSnapshot.assert(
            sheet
                .environment(\.dashboardMarketplaceStrings, DashboardMarketplacePreviewFixtures.strings)
                .environmentObject(host.context),
            suite: "MarketplaceSheetsSnapshotTests",
            named: name,
            size: CGSize(width: 402, height: height)
        )
    }

    private func install(
        _ id: String,
        reinstalls: Bool = false,
        choosesVersion: Bool = false
    ) async throws -> some View {
        await model.reload()
        let actions = MarketplaceActions(model: model)
        actions.strings = DashboardMarketplacePreviewFixtures.strings
        return try MarketplaceInstallSheet(
            request: MarketplaceInstallRequest(
                repository: #require(model.repository(id: id)),
                reinstalls: reinstalls,
                choosesVersion: choosesVersion
            ),
            actions: actions
        )
    }

    @Test func installingAnIntegration() async throws {
        try await assert(install("bin-day"), named: "install")
    }

    @Test func updating() async throws {
        try await assert(install("solar-forecast"), named: "update")
    }

    @Test func installingOverABuiltInIntegration() async throws {
        try await assert(install("sun-extended"), named: "install-replacing", height: 1100)
    }

    @Test func installingAnotherVersion() async throws {
        try await assert(install("solar-forecast", choosesVersion: true), named: "install-version", height: 1000)
    }

    @Test func installingACardWhoseResourceIsWrittenByHand() async throws {
        host.marketplaceServer.info = host.marketplaceServer.info.merging(["lovelace_mode": "yaml"])
        try await assert(install("energy-flow"), named: "install-manual-resource")
    }

    @Test func anIntegrationInUse() async throws {
        await model.reload()
        try await assert(
            MarketplaceInUseSheet(use: MarketplaceInUse(
                repository: #require(model.repository(id: "solar-forecast")),
                entries: host.marketplaceServer.entries.filter { $0.domain == "solar_forecast_plus" }
            )) {} onOpenIntegration: { _ in },
            named: "in-use",
            height: 800
        )
    }

    @Test func addingFromALink() async {
        await model.reload()
        await assert(MarketplaceAddFromLinkSheet(model: model), named: "add", height: 500)
    }

    @Test func addingFromALinkWithoutGitHub() async {
        host.marketplaceServer.info = host.marketplaceServer.info.merging(["github_connected": false])
        await model.reload()
        await assert(MarketplaceAddFromLinkSheet(model: model), named: "add-no-github", height: 500)
    }

    @Test func filters() async {
        await model.reload()
        await assert(
            MarketplaceFiltersSheet(
                filters: .constant(MarketplaceFilters(types: [.integration])),
                tab: .browse,
                types: model.types,
                categories: [
                    MarketplaceCategoryOption(slug: "energy", name: "Energy"),
                    MarketplaceCategoryOption(slug: "energy.solar", name: "Solar"),
                ],
                connectivity: [MarketplaceConnectivityOption(slug: "cloud", name: "Cloud")]
            ),
            named: "filters",
            height: 1200
        )
    }
}
#endif
