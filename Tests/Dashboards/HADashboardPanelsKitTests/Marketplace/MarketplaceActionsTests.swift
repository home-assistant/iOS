#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What the menus of the Marketplace ask before they change anything, and what they send then.
@MainActor
struct MarketplaceActionsTests {
    private let host = DashboardMarketplacePreviewFixtures.host()
    private let actions: MarketplaceActions<DashboardPanelsPreviewHost>

    init() {
        self.actions = MarketplaceActions(model: DashboardMarketplaceModel(host: host))
    }

    private var server: DashboardMarketplacePreviewServer { host.marketplaceServer }
    private var changes: [MarketplaceServerRequest] { server.requests.filter(\.changesServer) }

    private func repository(_ id: String) async throws -> MarketplaceRepository {
        await actions.model.reload()
        return try #require(actions.model.repository(id: id))
    }

    @Test func uninstallingIsAskedFirst() async throws {
        try await actions.uninstall(repository("nordic-night"))
        #expect(changes.isEmpty)
        #expect(actions.question?.isDestructive == true)
        await actions.question?.action()
        #expect(changes == [.uninstall(id: "nordic-night")])
        #expect(actions.model.repository(id: "nordic-night")?.isInstalled == false)
    }

    @Test func anIntegrationInUseLosesItsEntriesFirst() async throws {
        try await actions.uninstall(repository("solar-forecast"))
        guard case let .inUse(use) = actions.sheet else {
            Issue.record("The sheet of an integration in use should be up")
            return
        }
        #expect(use.entries.map(\.entryId) == ["solar-roof", "solar-shed"])
        #expect(changes.isEmpty)
        await withCheckedContinuation { continuation in
            actions.onUninstall = { continuation.resume() }
            actions.deleteAndUninstall(use)
            actions.sheetIsGone()
        }
        #expect(server.deletedEntryIds == ["solar-roof", "solar-shed"])
        #expect(changes == [.uninstall(id: "solar-forecast")])
    }

    @Test func nothingIsUninstalledWhenItIsUnknownWhatIsInUse() async throws {
        server.entriesFailure = "Unavailable"
        try await actions.uninstall(repository("tide-clock"))
        #expect(actions.notice?.text == "Unavailable")
        #expect(actions.question == nil)
        #expect(changes.isEmpty)
    }

    @Test func severalAreUninstalledWithTheirEntries() async throws {
        let repositories = try await [repository("solar-forecast"), repository("nordic-night")]
        var hasStarted = false
        await actions.uninstall(repositories) { hasStarted = true }
        #expect(!hasStarted)
        await actions.question?.action()
        #expect(hasStarted)
        #expect(server.deletedEntryIds == ["solar-roof", "solar-shed"])
        #expect(Set(changes.compactMap(\.uninstalledId)) == ["solar-forecast", "nordic-night"])
        #expect(changes.count == 2)
        #expect(actions.notice == nil)
    }

    @Test func whatCouldNotBeUninstalledIsNamed() async throws {
        server.failures = [(.uninstall(id: "nordic-night"), MarketplaceServerError(message: "In use"))]
        try await actions.uninstall([repository("nordic-night")]) {}
        await actions.question?.action()
        #expect(actions.notice?.text?.contains("Nordic Night: In use") == true)
    }

    @Test func aCustomRepositoryIsRemovedOnceThatIsAsked() async throws {
        try await actions.remove(repository("sun-extended"))
        #expect(changes.isEmpty)
        await actions.question?.action()
        #expect(changes == [.remove(id: "sun-extended")])
        #expect(actions.model.repository(id: "sun-extended") == nil)
    }

    @Test func dismissingEverythingNewSendsTheTypesOfThisServer() async {
        await actions.model.reload()
        actions.dismissAllNew(count: 1)
        #expect(changes.isEmpty)
        await actions.question?.action()
        #expect(changes == [.dismissNew(types: [.integration, .plugin, .template, .theme])])
    }

    @Test func anUpdateWithAnEntityGoesThroughItsDetails() async throws {
        await actions.model.reload()
        let answer = try await host.marketplace(.repository(id: "solar-forecast")).get()
        let details = try #require(MarketplaceRepositoryDetails(value: answer))
        actions.update(details)
        #expect(actions.sheet == nil)
        var withoutEntity = details
        withoutEntity.updateEntityId = nil
        actions.update(withoutEntity)
        #expect(actions.sheet != nil)
    }

    @Test func theDownloadSourceIsTheMarketplacesOwnOptions() async {
        await actions.openDownloadSource()
        #expect(actions.flow == .options(entryId: "marketplace", domain: "marketplace"))
    }

    /// Two installations that end while a third repository is looked at are each followed up.
    @Test func whatTwoInstallationsLeaveToDoComesOneAfterTheOther() async throws {
        let first = try await MarketplaceInstallRequest(repository: repository("bin-day"))
        let second = try await MarketplaceInstallRequest(repository: repository("weather-radar"))
        try await actions.install(repository("nordic-night"))
        actions.finish(first, followUp: .setUp(domain: "first"))
        actions.finish(second, followUp: .setUp(domain: "second"))
        #expect(actions.flow == nil)

        actions.sheet = nil
        actions.sheetIsGone()
        #expect(actions.flow == .config(handler: "first"))

        actions.flow = nil
        actions.finishFlow(nil)
        for _ in 0 ..< 100 where actions.flow == nil {
            try await Task.sleep(for: .milliseconds(20))
        }
        #expect(actions.flow == .config(handler: "second"))
    }

    @Test func aQuestionHoldsUpWhatComesAfterIt() async throws {
        let card = try await MarketplaceInstallRequest(repository: repository("energy-flow"))
        let integration = try await MarketplaceInstallRequest(repository: repository("bin-day"))
        actions.finish(card, followUp: .reload)
        actions.finish(integration, followUp: .setUp(domain: "bin_day"))
        #expect(actions.question?.confirm == "Reload")
        #expect(actions.flow == nil)
        actions.question = nil
        for _ in 0 ..< 100 where actions.flow == nil {
            try await Task.sleep(for: .milliseconds(20))
        }
        #expect(actions.flow == .config(handler: "bin_day"))
    }
}

private extension MarketplaceServerRequest {
    var uninstalledId: String? {
        if case let .uninstall(id) = self {
            return id
        }
        return nil
    }
}
#endif
