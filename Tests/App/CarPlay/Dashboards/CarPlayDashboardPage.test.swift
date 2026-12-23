@testable import HomeAssistant
import Shared
import Testing

struct CarPlayDashboardPageTests {
    private func destination(_ path: String, from page: CarPlayDashboardPage) -> CarPlayDashboardPage? {
        page.destination(navigationPath: path) { $0 == "dashboard-car" }
    }

    @Test func aTabOpensOnTheFirstViewOfItsDashboard() {
        #expect(CarPlayDashboardPage(tab: .init(serverId: nil, path: "home")) == .home(viewPath: "overview"))
        #expect(
            CarPlayDashboardPage(tab: .init(serverId: "server", path: "dashboard-car"))
                == .dashboard(urlPath: "dashboard-car", viewPath: nil)
        )
    }

    @Test func aRelativePathStaysInTheDashboard() {
        #expect(destination("areas-kitchen", from: .home(viewPath: "overview")) == .home(viewPath: "areas-kitchen"))
        #expect(
            destination("garage?edit=1", from: .dashboard(urlPath: "dashboard-car", viewPath: nil))
                == .dashboard(urlPath: "dashboard-car", viewPath: "garage")
        )
    }

    @Test func anAddressLeadsToAnotherDashboard() {
        let page = CarPlayDashboardPage.dashboard(urlPath: "lovelace", viewPath: nil)
        #expect(destination("/light?historyBack=1", from: page) == .home(viewPath: "light"))
        #expect(destination("/home/areas-kitchen", from: page) == .home(viewPath: "areas-kitchen"))
        #expect(
            destination("/dashboard-car/garage", from: page)
                == .dashboard(urlPath: "dashboard-car", viewPath: "garage")
        )
    }

    @Test(arguments: ["/config/areas/dashboard", "/energy", "", "/"])
    func anAddressOutsideTheDashboardsLeadsNowhere(path: String) {
        #expect(destination(path, from: .home(viewPath: "overview")) == nil)
    }
}
