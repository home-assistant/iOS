import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// A My Home Assistant link is followed in the app's own pages as the frontend's redirect page
/// would: to the page it names when the server runs what it needs and the user may see it, and
/// said to lead nowhere otherwise, in the frontend's words.
@MainActor
struct NativeHomeRouterMyLinksTests {
    private func router(
        components: Set<String> = ["energy", "lovelace"],
        isAdmin: Bool = true
    ) -> (NativeHomeRouter, NativeHomeRouterDataSourceStub) {
        let router = NativeHomeRouter(context: DashboardContext(hass: HomeAssistantSnapshot(components: components)))
        let dataSource = NativeHomeRouterDataSourceStub()
        dataSource.isAdmin = isAdmin
        router.dataSource = dataSource
        router.didMove(to: "/home")
        return (router, dataSource)
    }

    private func settle() async {
        for _ in 0 ..< 5 {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(5))
        }
    }

    @Test(arguments: [
        ("/_my_redirect/config_energy", "dashboards:/config/energy/electricity"),
        ("/_my_redirect/lovelace_dashboards", "dashboards:/config/lovelace/dashboards"),
        ("/_my_redirect/lovelace_resources/", "dashboards:/config/lovelace/resources"),
        ("/_my_redirect/developer_services", "system:/config/tools/action"),
        ("/_my_redirect/supervisor_logs", "system:/config/logs?provider=supervisor"),
    ])
    func aLinkOpensThePageItNames(address: String, route: String) async {
        let (router, dataSource) = router()

        router.open(address: address)
        await settle()

        #expect(router.path == [route])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func aLinkFromARowOfAPageIsFollowedToo() async {
        let (router, dataSource) = router()

        router.openPage("/_my_redirect/config_energy")
        await settle()

        #expect(router.path == ["dashboards:/config/energy/electricity"])
        withExtendedLifetime(dataSource) {}
    }

    @Test func aLinkToAPageOfItsOwnMovesTheAppThere() async {
        let (router, dataSource) = router()
        var moves: [String] = []
        router.onMove = { moves.append($0) }

        router.open(address: "/_my_redirect/profile")
        await settle()

        #expect(moves.count == 1)
        #expect(moves.first?.hasPrefix("/profile") == true)
        withExtendedLifetime(dataSource) {}
    }

    @Test func aLinkToTheAppsOwnSettingsOpensThem() async {
        let (router, dataSource) = router()
        var opened = 0
        router.onOpenSettings = { opened += 1 }

        router.open(address: "/_my_redirect/companion_app")
        await settle()

        #expect(opened == 1)
        #expect(router.path.isEmpty)
        withExtendedLifetime(dataSource) {}
    }

    @Test func aLinkTheServerLacksTheIntegrationForSaysSo() async {
        let (router, dataSource) = router(components: [])
        let words = DashboardsStrings.app.myLinks

        router.open(address: "/_my_redirect/config_energy")
        await settle()

        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction?.title == L10n.NativeHome.MyLink.title)
        #expect(router.unsupportedAction?.message == words.componentNotLoaded("energy"))
        withExtendedLifetime(dataSource) {}
    }

    @Test func anUnknownLinkAndOneMissingWhatItNeedsSaySo() async {
        let (router, dataSource) = router()
        let words = DashboardsStrings.app.myLinks

        router.open(address: "/_my_redirect/not_a_redirect")
        await settle()
        #expect(router.unsupportedAction?.message == words.notSupported)

        router.unsupportedAction = nil
        router.open(address: "/_my_redirect/supervisor_store")
        await settle()
        #expect(router.unsupportedAction?.message == words.noSupervisor)

        // A link that names an action without saying which.
        router.unsupportedAction = nil
        router.open(address: "/_my_redirect/developer_call_service")
        await settle()
        #expect(router.unsupportedAction?.message == words.urlError)
        #expect(router.path.isEmpty)
        withExtendedLifetime(dataSource) {}
    }

    @Test func theSettingsAreNotOpenedForAnybodyButAnAdministrator() async {
        let (router, dataSource) = router(isAdmin: false)

        router.open(address: "/_my_redirect/config_energy")
        await settle()

        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction?.message.contains("/config/energy") == true)
        #expect(router.unsupportedAction?.title == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func whatLeavesTheFrontendIsNotAPage() async {
        let (router, dataSource) = router()

        router.open(address: "/_my_redirect/oauth?state=abc&code=1")
        await settle()

        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction != nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func aLinkWaitsForTheServersPagesToBeKnown() async {
        let (router, dataSource) = router()
        dataSource.knowsThePages = false

        router.open(address: "/_my_redirect/config_energy")
        await settle()
        #expect(router.path.isEmpty)

        dataSource.knowsThePages = true
        router.dashboardDidChange()
        await settle()
        #expect(router.path == ["dashboards:/config/energy/electricity"])
        withExtendedLifetime(dataSource) {}
    }

    /// The frontend's own redirects are followed for any address the router is asked for.
    @Test(arguments: [
        ("/config/lovelace", "dashboards:/config/lovelace/dashboards"),
        ("/config/energy", "dashboards:/config/energy/electricity"),
        ("/config/tools/service", "system:/config/tools/action"),
        ("/developer-tools", "config:/config/tools"),
    ])
    func anAddressTheFrontendRedirectsOpensThePageItEndsOn(address: String, route: String) async {
        let (router, dataSource) = router()

        router.open(address: address)
        await settle()
        #expect(router.path == [route])

        router.popToRoot()
        router.openPage(address)
        await settle()
        #expect(router.path == [route])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    /// The website's address for a link is the server's own address for it.
    @Test func theWebsitesLinkIsTheServersRedirectAddress() async throws {
        let url = try #require(URL(string: "https://my.home-assistant.io/redirect/config_energy/?mobile=1"))
        let link = try #require(MyLink(url: url))
        #expect(link.key == "config_energy")
        let address = DashboardsRoute.myLink(link).address
        #expect(address.hasPrefix("/_my_redirect/config_energy"))
        #expect(MyLink(address: address) == link)
    }
}
