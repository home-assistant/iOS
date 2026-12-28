import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// Which dashboards can be a CarPlay tab, what each is called and how one is picked.
///
/// `.sharedState`: installs servers and a database in `Current`.
@Suite(.sharedState)
@MainActor
struct CarPlayDashboardTabTests {
    private let servers = FakeServerManager()
    private let server: Server

    init() throws {
        let database = try CarPlayTestDatabase.make()
        Current.database = { database }
        Current.servers = servers
        self.server = servers.addFake()
        try save([
            panel(server, "home", "Home", component: "home"),
            panel(server, "lovelace", "Overview", icon: "mdi:sofa"),
            panel(server, "dashboard-car", "", icon: nil),
            panel(server, "energy", "Energy", component: "energy"),
        ])
    }

    private func panel(
        _ server: Server,
        _ path: String,
        _ title: String,
        icon: String? = nil,
        component: String = "lovelace"
    ) -> AppPanel {
        AppPanel(
            serverId: server.identifier.rawValue,
            icon: icon,
            title: title,
            path: path,
            component: component,
            showInSidebar: true
        )
    }

    private func save(_ panels: [AppPanel]) throws {
        try Current.database().write { db in
            for panel in panels {
                try panel.insert(db)
            }
        }
    }

    private func tab(_ path: String) -> CarPlayDashboardTab {
        CarPlayDashboardTab(serverId: server.identifier.rawValue, path: path)
    }

    @Test func onlyDashboardsAreOffered() {
        #expect(Set(CarPlayDashboardTab.available(for: server)) == [tab("lovelace"), tab("dashboard-car")])
    }

    @Test func aDashboardIsCalledWhatTheServerCallsIt() {
        #expect(tab("lovelace").name == "Overview")
        #expect(tab("lovelace").icon == .sofaIcon)
        #expect(tab("dashboard-car").name == "dashboard-car")
        #expect(tab("dashboard-car").icon == .viewDashboardIcon)
        #expect(CarPlayDashboardTab(serverId: nil, path: "home").icon == .homeIcon)
        #expect(CarPlayDashboardTab(serverId: nil, path: "lovelace").name == "lovelace")
        #expect(CarPlayTab.dashboard(tab("lovelace")).name == "Overview")
        #expect(CarPlayTab.quickAccess.dashboard == nil)
    }

    @Test func withSeveralServersTheirNamesAndHomesAreTold() throws {
        let other = servers.addFake()
        try save([panel(other, "home", "Home", component: "home")])
        let home = CarPlayDashboardTab(serverId: other.identifier.rawValue, path: "home")

        #expect(CarPlayDashboardTab.available(for: other) == [home])
        #expect(home.detailedName == "\(L10n.CarPlay.Navigation.Tab.home) (\(other.info.name))")
        #expect(CarPlayTab.home.name == L10n.CarPlay.Navigation.Tab.home)
    }

    @Test func outsideTestFlightNoServersHomeIsOffered() throws {
        Current.isTestFlight = false
        let other = servers.addFake()
        try save([
            panel(other, "home", "Home", component: "home"),
            panel(other, "lovelace", "Overview"),
        ])

        #expect(CarPlayDashboardTab.available(for: other).map(\.path) == ["lovelace"])
    }

    @Test func aBrokenDatabaseOffersNothing() throws {
        let database = try CarPlayTestDatabase.broken()
        Current.database = { database }
        #expect(CarPlayDashboardTab.available(for: server).isEmpty)
        #expect(tab("lovelace").name == "lovelace")
    }

    @Test func pickingADashboardAddsItAsATab() async throws {
        let viewModel = CarPlayConfigurationViewModel()
        let driver = await SwiftUIScreenDriver.show(CarPlayTabsSelectionView(viewModel: viewModel))
        defer { driver.close() }
        let addRow = IndexPath(item: driver.rowCount(inSection: 0) - 2, section: 0)

        await driver.tapRow(addRow)
        await #expect(driver.waitUntil { driver.presented != nil })
        try await #require(driver.tapButton(titled: "Overview"))

        #expect(viewModel.config.tabs.last == .dashboard(tab("lovelace")))
        await #expect(driver.waitUntil { driver.presented == nil })
    }

    @Test func thePickerLeavesOutWhatIsATabAlreadyAndCanBeClosed() async throws {
        _ = servers.addFake()
        let excluded = CarPlayDashboardTab.available(for: server)
        let empty = await SwiftUIScreenDriver.show(CarPlayDashboardPickerView(excluded: excluded) { _ in })
        let emptyLabels = await empty.accessibilityLabels()
        #expect(emptyLabels.contains(L10n.CarPlay.Config.Tabs.Dashboard.Empty.title))
        empty.close()

        let driver = await SwiftUIScreenDriver.show(CarPlayDashboardPickerView(excluded: []) { _ in })
        defer { driver.close() }
        let labels = await driver.accessibilityLabels()
        #expect(labels.contains { $0.localizedCaseInsensitiveContains(server.info.name) })
        #expect(driver.barButtons.count == 1)
        await driver.tapBarButton()
    }

    @Test func theCarOffersTheDashboardsToo() {
        let tabs = CarPlayServerListViewModel().selectableTabs
        #expect(tabs.contains(.home))
        #expect(tabs.contains(.dashboard(tab("lovelace"))))
    }
}
