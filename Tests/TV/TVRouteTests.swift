@testable import Shared
import Testing
@testable import TVApp

struct TVRouteTests {
    private let home = TVRoute.home(viewPath: "overview")
    private let dashboard = TVRoute.dashboard(urlPath: "tv-room", viewPath: nil)

    private func route(_ path: String, from current: TVRoute) -> TVRoute? {
        TVRoute(path: path, from: current, dashboards: ["lovelace", "tv-room"])
    }

    @Test func aRelativePathStaysInTheDashboardItIsIn() {
        #expect(route("areas-kitchen", from: home) == .home(viewPath: "areas-kitchen"))
        #expect(route("lights", from: dashboard) == .dashboard(urlPath: "tv-room", viewPath: "lights"))
    }

    @Test func anAddressLeadsAcrossDashboards() {
        #expect(route("/home/areas-kitchen", from: dashboard) == .home(viewPath: "areas-kitchen"))
        #expect(route("/tv-room/0", from: home) == .dashboard(urlPath: "tv-room", viewPath: "0"))
        #expect(route("/lovelace", from: home) == .dashboard(urlPath: "lovelace", viewPath: nil))
    }

    @Test func theQueryIsLeftOut() {
        #expect(route("areas-kitchen?historyBack=1", from: home) == .home(viewPath: "areas-kitchen"))
        #expect(route("lights#top", from: dashboard) == .dashboard(urlPath: "tv-room", viewPath: "lights"))
    }

    @Test(arguments: ["/config/areas", "/energy", "/history"])
    func aPageTheTVHasNothingForLeadsNowhere(path: String) {
        #expect(route(path, from: home) == nil)
    }
}
