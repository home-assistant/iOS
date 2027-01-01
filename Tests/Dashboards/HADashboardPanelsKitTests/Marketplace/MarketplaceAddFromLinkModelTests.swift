#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// How a pasted address becomes a repository, and what is asked on the way.
@MainActor
struct MarketplaceAddFromLinkModelTests {
    private let host = DashboardMarketplacePreviewFixtures.host()
    private let strings = DashboardMarketplaceStrings()
    private let address = "https://github.com/nora/lamp-card"

    private var server: DashboardMarketplacePreviewServer { host.marketplaceServer }
    private var changes: [MarketplaceServerRequest] { server.requests.filter(\.changesServer) }

    private func form() async -> MarketplaceAddFromLinkModel<DashboardPanelsPreviewHost> {
        let model = DashboardMarketplaceModel(host: host)
        await model.reload()
        let form = MarketplaceAddFromLinkModel(model: model)
        form.link = " \(address) "
        return form
    }

    @Test func whatTheServerCanTellIsNotAsked() async {
        let form = await form()
        await form.add(strings: strings)
        #expect(changes == [.add(address: address, type: .integration)])
        #expect(form.isAdded)
        #expect(form.model.repositories?.contains { $0.fullName == "nora/lamp-card" } == true)
    }

    @Test func severalTypesAreAPickOfThem() async {
        server.detected = ["categories": ["plugin", "theme"]]
        let form = await form()
        await form.add(strings: strings)
        #expect(changes.isEmpty)
        #expect(form.types == [.plugin, .theme])
        #expect(!form.canAdd)
        form.type = .theme
        #expect(form.canAdd)
        await form.add(strings: strings)
        #expect(changes == [.add(address: address, type: .theme)])
    }

    @Test func noTypeIsAPickOfAllAndAnotherLinkStartsOver() async {
        server.detected = ["categories": []]
        let form = await form()
        await form.add(strings: strings)
        #expect(form.types == [.integration, .plugin, .template, .theme])
        form.type = .plugin
        form.link = "nora/other"
        #expect(form.detected == nil)
        #expect(form.type == .unknown)
    }

    @Test func withoutGitHubItSignsInFirst() async {
        server.info = server.info.merging(["github_connected": false])
        let form = await form()
        await form.add(strings: strings)
        #expect(changes == [.connectGitHub] || changes.isEmpty)
        #expect(form.gitHub.flow == .resume(type: .configFlow, flowId: "github", handler: "marketplace"))
        #expect(!form.isAdded)
    }

    @Test func whatIsWrongWithTheAddressIsSaid() async {
        server.failures = [(.detect(address: address), MarketplaceServerError(message: "Not a repository"))]
        let form = await form()
        await form.add(strings: strings)
        #expect(form.error == "Not a repository")
        #expect(!form.isWaiting)
    }

    @Test func anotherPressWhileGitHubIsConnectedStartsNothing() async {
        server.info = server.info.merging(["github_connected": false])
        let form = await form()
        await form.add(strings: strings)
        #expect(form.isWaiting)
        #expect(!form.canAdd)
        await form.add(strings: strings)
        #expect(server.requests.filter { $0 == .connectGitHub }.count == 1)

        // The flow was left: it can be tried again.
        form.gitHub.finish(nil)
        for _ in 0 ..< 100 where form.isWaiting {
            await Task.yield()
        }
        #expect(form.canAdd)
    }
}
#endif
