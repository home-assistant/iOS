#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What the install sheet reads, warns of and sends, and what it leaves to be done.
@MainActor
struct MarketplaceInstallModelTests {
    private let host = DashboardMarketplacePreviewFixtures.host()
    private let actions: MarketplaceActions<DashboardPanelsPreviewHost>

    init() {
        self.actions = MarketplaceActions(model: DashboardMarketplaceModel(host: host))
    }

    private var server: DashboardMarketplacePreviewServer { host.marketplaceServer }

    private func sheet(
        _ id: String,
        choosesVersion: Bool = false
    ) async throws -> MarketplaceInstallModel<DashboardPanelsPreviewHost> {
        await actions.model.reload()
        try actions.install(#require(actions.model.repository(id: id)), choosesVersion: choosesVersion)
        guard case let .install(request) = actions.sheet else {
            throw CancellationError()
        }
        let model = MarketplaceInstallModel(request: request, actions: actions)
        await model.load()
        return model
    }

    @Test func aNewIntegrationIsInstalledAndThenSetUp() async throws {
        let model = try await sheet("bin-day")
        #expect(model.canInstall)
        await model.install()
        #expect(server.requests.contains(
            .install(id: "bin-day", version: "0.4.0", confirmsReplacingBuiltIn: false)
        ))
        #expect(actions.sheet == nil)
        #expect(actions.flow == nil)
        actions.sheetIsGone()
        #expect(actions.flow == .config(handler: "bin_day"))
        #expect(actions.model.installing.isEmpty)
    }

    @Test func aBuiltInIntegrationIsReplacedOnlyOnceThatIsAccepted() async throws {
        let model = try await sheet("sun-extended")
        #expect(!model.canInstall)
        await model.install()
        #expect(!server.requests.contains { $0.changesServer })
        model.plan?.isReplacementAccepted = true
        #expect(model.canInstall)
        await model.install()
        #expect(server.requests.contains { request in
            if case .install(id: "sun-extended", version: _, confirmsReplacingBuiltIn: true) = request {
                return true
            }
            return false
        })
    }

    @Test func aCardAsksToLoadTheResourcesAgain() async throws {
        let model = try await sheet("energy-flow")
        await model.install()
        actions.sheetIsGone()
        #expect(actions.question?.confirm == "Reload")
        await actions.question?.action()
        #expect(server.reloads == 1)
    }

    @Test func aHostWithoutResourcesIsNotAskedToLoadThem() async throws {
        server.reloadsResources = false
        let model = try await sheet("energy-flow")
        await model.install()
        actions.sheetIsGone()
        #expect(actions.question == nil)
    }

    @Test func theVersionsAreReadWhenOneIsChosen() async throws {
        let model = try await sheet("solar-forecast", choosesVersion: true)
        let release = try #require(model.releases?.last)
        model.plan?.select(version: release.tag)
        await model.install()
        #expect(server.requests.contains(
            .install(id: "solar-forecast", version: release.tag, confirmsReplacingBuiltIn: false)
        ))
    }

    @Test func versionsThatCouldNotBeReadCanBeAskedForAgain() async throws {
        server.failures = [(.releases(id: "solar-forecast"), MarketplaceServerError(message: "No"))]
        let model = try await sheet("solar-forecast", choosesVersion: true)
        #expect(model.isReleasesFailure)
        #expect(model.error == nil)
        server.failures = []
        await model.loadReleases()
        #expect(!model.isReleasesFailure)
        #expect(model.releases?.isEmpty == false)
    }

    @Test func aFailureStaysOnTheSheetAndGoesToThePageOnceItIsClosed() async throws {
        let request = MarketplaceServerRequest.install(id: "bin-day", version: "0.4.0", confirmsReplacingBuiltIn: false)
        server.failures = [(request, MarketplaceServerError(message: "No space left"))]
        let model = try await sheet("bin-day")
        await model.install()
        #expect(model.error == "No space left")
        #expect(actions.notice == nil)
        #expect(!model.isInstalling)
        model.isShown = false
        await model.install()
        #expect(actions.notice?.text == "No space left")
    }

    @Test func gitHubAskingForPatienceOffersToSignIn() async throws {
        server.failures = [(
            .repository(id: "bin-day"),
            MarketplaceServerError(code: .gitHubRateLimited, message: "Rate limit")
        )]
        let model = try await sheet("bin-day")
        #expect(model.plan == nil)
        #expect(model.error != nil)
        await model.gitHub.question?.action()
        #expect(server.requests.last == .connectGitHub)
        #expect(model.gitHub.flow == .resume(type: .configFlow, flowId: "github", handler: "marketplace"))
    }

    @Test func oneIsNotInstalledTwiceAtOnce() async throws {
        let model = try await sheet("bin-day")
        actions.model.installing = ["bin-day"]
        await model.install()
        #expect(!server.requests.contains { $0.changesServer })
        #expect(model.error != nil)
    }

    @Test func aSheetGitHubTurnedAwayIsReadOnceItIsConnected() async throws {
        server.failures = [(
            .repository(id: "bin-day"),
            MarketplaceServerError(code: .gitHubRateLimited, message: "Too many")
        )]
        let model = try await sheet("bin-day")
        #expect(model.plan == nil)
        #expect(model.error != nil)

        server.failures = []
        await model.gitHub.question?.action()
        let done = try #require(DataEntryFlowStep([
            "type": "abort", "flow_id": "github", "handler": "marketplace", "reason": "reconfigure_successful",
        ]))
        model.gitHub.finish(done)
        for _ in 0 ..< 200 where model.plan == nil {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(model.plan?.repository.id == "bin-day")
        #expect(model.error == nil)
    }
}
#endif
