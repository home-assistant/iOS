@testable import HomeAssistant
import Testing

/// The addresses of the native home's views, and the routes its stacks push.
struct NativeHomePathTests {
    @Test func aViewsAddressIsUnderTheHomePanelOrItsSummarysOwn() {
        #expect(NativeHomePath.address(forViewPath: NativeHomePath.overview) == "/home")
        #expect(NativeHomePath.address(forViewPath: "areas-kitchen") == "/home/areas-kitchen")
        #expect(NativeHomePath.address(forViewPath: "light") == "/light")
        #expect(NativeHomePath.viewPath(forAddress: "/light") == "light")
        #expect(NativeHomePath.viewPath(forAddress: "/home") == NativeHomePath.overview)
        #expect(NativeHomePath.viewPath(forAddress: nil) == nil)
        #expect(NativeHomePath.viewPath(forAddress: "/energy") == nil)
    }

    @Test func theViewOfAnAreaNamesIt() {
        #expect(NativeHomePath.areaId(forViewPath: "areas-living_room") == "living_room")
        #expect(NativeHomePath.areaId(forViewPath: "lights") == nil)
        #expect(NativeHomePath.areaId(forViewPath: NativeHomePath.overview) == nil)
    }

    @Test func aNavigationPathNamesAViewOfTheHome() {
        #expect(NativeHomePath.viewPath(forNavigationPath: "/home/areas-kitchen?edit=1") == "areas-kitchen")
        #expect(NativeHomePath.viewPath(forNavigationPath: "areas-kitchen") == "areas-kitchen")
        #expect(NativeHomePath.viewPath(forNavigationPath: "") == nil)
    }

    @Test func aRouteToAUsersDashboardNamesItAndItsView() throws {
        let route = NativeHomePath.route(urlPath: "rooms", viewId: "second")
        #expect(route == "/rooms/second")
        #expect(NativeHomePath.isDashboardRoute(route))
        #expect(!NativeHomePath.isDashboardRoute("areas-kitchen"))

        let location = try #require(NativeHomePath.dashboardLocation(forRoute: route))
        #expect(location.urlPath == "rooms")
        #expect(location.viewPath == "second")
        let first = try #require(NativeHomePath.dashboardLocation(forRoute: "/rooms"))
        #expect(first.urlPath == "rooms")
        #expect(first.viewPath == nil)
        #expect(NativeHomePath.dashboardLocation(forRoute: "/") == nil)
        #expect(NativeHomePath.dashboardLocation(forRoute: "areas-kitchen") == nil)
    }
}
