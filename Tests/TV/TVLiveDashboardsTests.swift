import Foundation
import HAKit
@testable import Shared
import Testing
@testable import TVApp

/// What the TV makes of a change made on another device.
@MainActor
struct TVLiveDashboardsTests {
    private func panel(_ urlPath: String, title: String, isInSidebar: Bool = true) -> HADashboardValue {
        [
            "component_name": "lovelace",
            "url_path": .string(urlPath),
            "title": .string(title),
            "show_in_sidebar": .bool(isInSidebar),
        ]
    }

    private var home: DashboardCacheContents {
        let dashboard: HADashboardValue =
            ["views": [["title": "One", "cards": [["type": "markdown", "content": "Hi"]]]]]
        return DashboardCacheContents(
            responses: [
                DashboardServerData.Key.panels: [
                    "attic": panel("attic", title: "Attic"),
                    "cellar": panel("cellar", title: "Cellar"),
                    "secret": panel("secret", title: "Secret", isInSidebar: false),
                ],
            ],
            dashboards: ["attic": dashboard, "cellar": dashboard, "secret": dashboard],
            entities: []
        )
    }

    private func model(isConnected: Bool = false) throws -> TVHomeModel {
        let defaults = try #require(UserDefaults(suiteName: "TVLiveDashboardsTests-\(UUID().uuidString)"))
        let servers = ServerManager(defaults: defaults, makeTokenStore: { _ in HAInMemoryTokenStore() })
        let server = servers.add(
            ServerInfo(name: "Demo", urls: [], clientID: "client"),
            token: HATokenInfo(accessToken: "", refreshToken: "", expiration: .distantFuture)
        )
        return TVHomeModel(server: server, defaults: defaults, isConnected: { isConnected })
    }

    private func modelWithDashboards() async throws -> TVHomeModel {
        let model = try model()
        let serverId = model.server.identifier.rawValue
        TVHomeCache.save(home, serverId: serverId)
        await model.restore()
        TVHomeCache.remove(serverId: serverId)
        return model
    }

    @Test func whatIsReadAgainFitsTheEvent() {
        #expect(TVHomeEvent.dashboardUpdated.effect == .dashboards)
        for event in TVHomeEvent.allCases where event != .dashboardUpdated {
            #expect(event.effect == .home)
        }
    }

    /// It is gone to from the cards that lead to it, as in the frontend.
    @Test func aDashboardThatIsNotInTheSidebarIsNoTab() async throws {
        let model = try await modelWithDashboards()
        #expect(model.sidebarDashboards.map(\.urlPath) == ["attic", "cellar"])
        #expect(model.route(path: "/secret", from: .home(viewPath: "overview")) != nil)
    }

    @Test func theTabsFollowTheUsersSidebar() async throws {
        let model = try await modelWithDashboards()
        model.serverDidSend(["panelOrder": ["cellar", "attic"]], for: .sidebar)
        #expect(model.sidebarDashboards.map(\.urlPath) == ["cellar", "attic"])
        model.serverDidSend(["panelOrder": ["cellar"], "hiddenPanels": ["attic"]], for: .sidebar)
        #expect(model.sidebarDashboards.map(\.urlPath) == ["cellar"])
        // Back to how it is by default.
        model.serverDidSend(nil, for: .sidebar)
        #expect(model.sidebarDashboards.map(\.urlPath) == ["attic", "cellar"])
    }

    /// The next launch has the tabs in their place before the server answers.
    @Test func theSidebarIsRestored() async throws {
        let model = try model()
        let serverId = model.server.identifier.rawValue
        var responses = home.responses
        responses[TVUserData.sidebar.rawValue] = ["panelOrder": ["cellar", "attic"]]
        TVHomeCache.save(
            DashboardCacheContents(responses: responses, dashboards: home.dashboards, entities: []),
            serverId: serverId
        )
        await model.restore()
        #expect(model.sidebarDashboards.map(\.urlPath) == ["cellar", "attic"])
        TVHomeCache.remove(serverId: serverId)
    }

    @Test func theConnectionIsClosedInTheBackground() throws {
        let model = try model()
        model.server.connection.connect()
        model.pause()
        guard case .disconnected(reason: .disconnected) = model.server.connection.state else {
            Issue.record("the connection was left open")
            return
        }
    }
}
