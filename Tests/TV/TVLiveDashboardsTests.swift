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

    /// It is behind the views of that dashboard, and of no other.
    @Test func aDashboardsBackgroundIsItsOwn() async throws {
        let model = try model()
        var dashboards = home.dashboards
        dashboards["cellar"] = ["background": ["image": "/local/cellar.jpg"], "views": [["title": "One"]]]
        model.draw(DashboardCacheContents(responses: home.responses, dashboards: dashboards, entities: []))
        let cellar = model.background(for: .dashboard(urlPath: "cellar", viewPath: nil))
        #expect(cellar?.image?.source == "/local/cellar.jpg")
        #expect(model.background(for: .dashboard(urlPath: "attic", viewPath: nil)) == nil)
        #expect(model.background(for: .home(viewPath: "overview")) == nil)
    }

    /// A page is drawn as it was while it closes.
    @Test func aPageThatIsGoneIsStillKnown() async throws {
        let model = try await modelWithDashboards()
        let route = TVRoute.dashboard(urlPath: "attic", viewPath: nil)
        #expect(model.lastView(for: route) == nil)
        #expect(model.view(for: route)?.title == "One")

        model.draw(DashboardCacheContents(responses: [:], dashboards: [:], entities: []))
        #expect(model.view(for: route) == nil)
        #expect(model.lastView(for: route)?.title == "One")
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

    /// The default one is never hidden, which is why it matters which one it is.
    @Test func theOverviewIsATabWhereItIsOne() {
        let overview: HADashboardValue = ["component_name": "lovelace", "url_path": "lovelace"]
        let home: HADashboardValue = ["component_name": "home", "url_path": "home", "title": "Home"]
        let titled: HADashboardValue = [
            "component_name": "lovelace",
            "url_path": "lovelace",
            "title": "Overview",
            "config": ["mode": "storage"],
        ]
        let attic = panel("attic", title: "Attic")
        let hidden: HADashboardValue = ["hiddenPanels": ["lovelace"]]

        // From before the home dashboard.
        #expect(TVSidebar.dashboards(panels: ["lovelace": overview, "attic": attic], settings: [:]) == [
            "lovelace", "attic",
        ])
        // The home is what the user opens on.
        #expect(TVSidebar.dashboards(
            panels: ["lovelace": overview, "home": home, "attic": attic],
            settings: [:]
        ) == ["attic"])
        #expect(TVSidebar.dashboards(
            panels: ["lovelace": titled, "home": home, "attic": attic],
            settings: [.sidebar: hidden]
        ) == ["attic"])
        // Everybody opens on the overview, except one who chose the attic.
        let everybody: HADashboardValue = ["default_panel": "lovelace"]
        #expect(TVSidebar.dashboards(
            panels: ["lovelace": titled, "home": home, "attic": attic],
            settings: [.sidebar: hidden, .systemCore: everybody]
        ) == ["lovelace", "attic"])
        #expect(TVSidebar.dashboards(
            panels: ["lovelace": titled, "home": home, "attic": attic],
            settings: [.sidebar: hidden, .systemCore: everybody, .core: ["default_panel": "attic"]]
        ) == ["attic"])
    }

    @Test func settingsAreAskedForAsTheFrontendDoes() {
        #expect(TVFrontendSetting.allCases.map(\.key) == ["sidebar", "core", "core", "theme", "language"])
        #expect(TVFrontendSetting.allCases.filter { $0.subscription == .frontendSystemData } == [.systemCore])
        #expect(TVFrontendSetting.allCases.filter(\.isOfSidebar) == [.sidebar, .core, .systemCore])
    }

    /// The next launch has the tabs in their place before the server answers.
    @Test func theSidebarIsRestored() async throws {
        let model = try model()
        let serverId = model.server.identifier.rawValue
        var responses = home.responses
        responses[TVFrontendSetting.sidebar.rawValue] = ["panelOrder": ["cellar", "attic"]]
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
