import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing

/// The settings pages the app draws are found by the addresses the frontend gives them, come back
/// from the routes of a native stack as the page they were pushed as, and the router pushes them,
/// from a tap or a link, for an administrator.
@MainActor
struct NativeConfigPageTests {
    @Test(arguments: [
        ("/config/updates", NativeConfigPage.updates),
        ("/config/repairs", .repairs),
        ("/config/areas", .areas),
        ("/config/areas/dashboard", .areas),
        ("/config/areas/area/living_room", .area("living_room")),
        ("/config/devices", .devices),
        ("/config/devices/dashboard?historyBack=1", .devices),
        ("/config/devices/device/abc123", .device("abc123")),
        ("/config/entities", .entities),
        ("/config/integrations", .integrations),
        ("/config/integrations/dashboard", .integrations),
        ("/config/integrations/integration/hue#entry", .integration("hue")),
        ("/config/automation", .automations),
        ("/config/automation/dashboard", .automations),
        ("/config/scene/dashboard", .scenes),
        ("/config/script", .scripts),
        ("/config/helpers", .helpers),
        ("/config/labels", .labels),
        ("/config/tags", .tags),
        ("/config/person", .people),
        ("/config/zone", .zones),
        ("/config/users", .users),
    ])
    func anAddressIsThePageTheFrontendShowsThere(address: String, page: NativeConfigPage) {
        #expect(NativeConfigPage(address: address) == page)
    }

    @Test(arguments: [
        "/config",
        "/config/integrations/dashboard/add",
        "/config/automation/edit/1700000000001",
        "/config/areas/area/",
        "/config/devices/device/abc/extra",
        "/home",
    ])
    func anyOtherAddressIsNoneOfThem(address: String) {
        #expect(NativeConfigPage(address: address) == nil)
    }

    @Test(arguments: [
        NativeConfigPage.updates, .repairs, .areas, .area("living room"), .devices, .device("abc123"), .entities,
        .integrations, .integration("hue"), .automations, .scenes, .scripts, .helpers, .labels, .tags, .people,
        .zones, .users,
    ])
    func aPageComesBackFromItsRouteAndItsAddress(page: NativeConfigPage) {
        #expect(NativeConfigPage(route: page.route) == page)
        #expect(NativeConfigPage(address: page.address) == page)
    }

    @Test func aRouteIsToldApartFromTheDashboardsViews() {
        #expect(NativeConfigPage.area("kitchen").route == "config:/config/areas/area/kitchen")
        #expect(NativeConfigPage(route: "/lovelace/rooms") == nil)
        #expect(NativeConfigPage(route: "areas-kitchen") == nil)
    }

    @Test func everyPageIsFoundByItsAddressAndItsRoute() {
        for page in NativeConfigPage.fixedPages.map(\.page) {
            #expect(NativeConfigPage(address: page.address) == page)
            #expect(NativeConfigPage(route: page.route) == page)
        }
        #expect(Set(NativeConfigPage.fixedPages.map(\.page.address)).count == NativeConfigPage.fixedPages.count)
    }

    @Test func aPageIsFoundByTheFrontendsOtherAddressesForIt() {
        #expect(NativeConfigPage(address: "/config/logs?filter=hue") == .logs)
        #expect(NativeConfigPage(address: "/config/system/") == .system)
        #expect(NativeConfigPage(address: "/config/backup/overview") == .backups)
        #expect(NativeConfigPage(address: "/config/voice-assistants/expose") == .voiceAssistants)
        #expect(NativeConfigPage(address: "/developer-tools/state") == .toolsStates)
        #expect(NativeConfigPage(address: "/developer-tools/service") == .toolsActions)
        #expect(NativeConfigPage(address: "/config/tools/template") == .toolsTemplate)
        #expect(NativeConfigPage(address: "/developer-tools/yaml") == .toolsYAML)
        #expect(NativeConfigPage(address: "/config/tools/assist") == .toolsAssist)
        #expect(NativeConfigPage(address: "/config/tools/action-history") == nil)
    }

    @Test func theSystemsAndDevelopersPagesArePushedFromALink() async {
        let router = NativeHomeRouter(context: DashboardContext())
        let dataSource = NativeHomeRouterDataSourceStub()
        router.dataSource = dataSource
        router.didMove(to: "/home")

        router.open(address: "/developer-tools/template")
        for _ in 0 ..< 5 {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(5))
        }

        #expect(router.path == [NativeConfigPage.toolsTemplate.route])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func theSettingsFirstPageOpensTheAppsSettings() {
        let router = NativeHomeRouter(context: DashboardContext())
        // The router holds its data source weakly.
        let dataSource = NativeHomeRouterDataSourceStub()
        router.dataSource = dataSource
        var opened = 0
        router.onOpenSettings = { opened += 1 }

        router.openPage("/config/dashboard")

        #expect(opened == 1)
        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }
}
