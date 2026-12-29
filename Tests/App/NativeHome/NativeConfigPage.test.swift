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
        ("/config/devices", .devices),
        ("/config/devices/dashboard?historyBack=1", .devices),
        ("/config/entities", .entities),
        ("/config/integrations", .integrations),
        ("/config/integrations/dashboard", .integrations),
        ("/config/automation", .automations),
        ("/config/automation/dashboard", .automations),
        ("/config/scene/dashboard", .scenes),
        ("/config/script", .scripts),
        ("/config/helpers", .helpers),
        ("/config/helpers?historyBack=1", .helpers),
        ("/config/system#top", .system),
        ("/config/tools", .tools),
    ])
    func anAddressIsThePageTheFrontendShowsThere(address: String, page: NativeConfigPage) {
        #expect(NativeConfigPage(address: address) == page)
    }

    @Test(arguments: [
        "/config",
        "/config/integrations/dashboard/remove",
        "/hacs",
        "/config/areas/area/",
        "/config/devices/device/abc/extra",
        "/home",
        // The registries' pages are the kit's, read from the address in full.
        "/config/areas",
        "/config/areas/area/living_room",
        "/config/devices/device/abc123",
        "/config/integrations/integration/hue",
        "/config/integrations/dashboard/add",
        "/config/helpers/add",
        "/config/labels",
        "/config/tags",
        "/config/person",
        "/config/zone",
        "/config/users",
        // The system's pages, the developer tools' tabs and the discovery browsers are the kit's too.
        "/config/general",
        "/config/logs",
        "/config/network",
        "/config/storage",
        "/config/hardware",
        "/config/backup",
        "/config/backup/backups",
        "/config/tools/state",
        "/developer-tools/service",
        "/config/tools/template",
        "/config/tools/event",
        "/config/tools/statistics",
        // So are the automation, script and scene editors, the traces and the blueprints.
        "/config/automation/edit/1700000000001",
        "/config/script/trace/good_night",
        "/config/blueprint/dashboard",
        // So are the voice assistants' pages.
        "/config/voice-assistants",
        "/config/voice-assistants/expose",
    ])
    func anyOtherAddressIsNoneOfThem(address: String) {
        #expect(NativeConfigPage(address: address) == nil)
    }

    @Test(arguments: [
        NativeConfigPage.updates, .repairs, .devices, .entities, .integrations, .automations, .scenes, .scripts,
        .helpers, .system, .tools, .toolsYAML, .toolsAssist,
        .automationsUsing(blueprint: "homeassistant/motion light.yaml"), .scriptsUsing(blueprint: "a&b.yaml"),
    ])
    func aPageComesBackFromItsRouteAndItsAddress(page: NativeConfigPage) {
        #expect(NativeConfigPage(route: page.route) == page)
        #expect(NativeConfigPage(address: page.address) == page)
    }

    /// A blueprint counts only where something can use one, and only when it is named.
    @Test(arguments: [
        ("/config/automation/dashboard?blueprint=", NativeConfigPage.automations),
        ("/config/script/dashboard?blueprint", .scripts),
        ("/config/scene/dashboard?blueprint=a.yaml", .scenes),
    ])
    func aListWithoutABlueprintToFilterByIsTheWholeList(address: String, page: NativeConfigPage) {
        #expect(NativeConfigPage(address: address) == page)
    }

    @Test func aRouteIsToldApartFromTheDashboardsViews() {
        #expect(NativeConfigPage.updates.route == "config:/config/updates")
        #expect(NativeConfigPage(route: "registries:/config/labels") == nil)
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
        #expect(NativeConfigPage(address: "/config/updates?filter=hue") == .updates)
        #expect(NativeConfigPage(address: "/config/system/") == .system)
        #expect(NativeConfigPage(address: "/developer-tools") == .tools)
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

        #expect(router.path == [NativeSettingsPage.system(.toolsTemplate).route])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    /// A page pushed while an entity's details, the notifications or the search are up would
    /// land under them, unseen: they are taken down first.
    @Test func aPagePushedWhileASheetCoversThePageTakesTheSheetDown() {
        let router = NativeHomeRouter(context: DashboardContext())
        let dataSource = NativeHomeRouterDataSourceStub()
        router.dataSource = dataSource
        router.didMove(to: "/home")
        router.moreInfo = DashboardMoreInfoTarget(entityId: "light.ceiling", sourceID: nil)
        router.isShowingNotifications = true
        router.isShowingSearch = true

        router.openPage("/config/devices/device/abc")

        #expect(router.moreInfo == nil)
        #expect(!router.isShowingNotifications)
        #expect(!router.isShowingSearch)
        #expect(router.path == [NativeSettingsPage.registries(.device(deviceId: "abc")).route])
        withExtendedLifetime(dataSource) {}
    }

    @Test func aCameraAskedForFromAnEntitysDetailsTakesTheirPlace() async {
        let router = NativeHomeRouter(context: DashboardContext())
        router.moreInfo = DashboardMoreInfoTarget(entityId: "light.ceiling", sourceID: nil)

        router.presentCamera(entityId: "camera.front_door")
        for _ in 0 ..< 5 where router.camera == nil {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(5))
        }

        #expect(router.camera?.entityId == "camera.front_door")
        #expect(router.moreInfo == nil)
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
