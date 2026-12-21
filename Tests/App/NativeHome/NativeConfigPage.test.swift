@testable import HomeAssistant
import Testing

/// The settings pages the app draws are found by the addresses the frontend gives them, and come
/// back from the routes of a native stack as the page they were pushed as.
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
        "/config/system",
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
}
