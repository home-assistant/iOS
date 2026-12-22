import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing

/// What the native home's search lists and narrows to.
struct NativeHomeSearchTests {
    @Test func theScopesAreTheQuickBarsSections() {
        #expect(NativeHomeSearchScope.allCases.map(\.rawValue) == ["all", "pages", "entities", "devices", "areas"])
        #expect(NativeHomeSearchScope.all.kinds == Set(DashboardSearchKind.allCases))
        // Pages take the settings with them.
        #expect(NativeHomeSearchScope.pages.kinds == [.page, .setting])
        #expect(NativeHomeSearchScope.devices.kinds == [.device])
        for scope in NativeHomeSearchScope.allCases {
            #expect(!scope.title.isEmpty)
        }
        for kind in DashboardSearchKind.allCases {
            #expect(!kind.sectionTitle.isEmpty)
        }
    }

    @Test func devicesAndAreasAreAnAdministratorsToSearch() {
        #expect(NativeHomeSearchScope.available(isAdmin: true) == NativeHomeSearchScope.allCases)
        #expect(NativeHomeSearchScope.available(isAdmin: false) == [.all, .pages, .entities])
    }

    @Test func theSettingsAreFoundWithWhereTheyAre() throws {
        let admin = NativeHomeSearchSettings.items(hass: HomeAssistantSnapshot(user: DashboardUser(
            id: "u",
            isAdmin: true
        )))
        let devices = try #require(admin.first { $0.title == ConfigDashboardPage.devices.title })
        #expect(devices.kind == .setting)
        #expect(devices.keywords == [ConfigDashboardPage.devices.summary])
        if case let .setting(id) = devices.target {
            #expect(NativeHomeSearchSettings.homeAssistantPage(id) == .devices)
            #expect(NativeHomeSearchSettings.appItem(id) == nil)
        } else {
            Issue.record("Devices & services does not lead to a setting")
        }
        let servers = try #require(admin.first { $0.title == SettingsItem.servers.title })
        if case let .setting(id) = servers.target {
            #expect(NativeHomeSearchSettings.appItem(id) == .servers)
        }
        // Without Home Assistant's pages for anyone else, the app's own are still found.
        let anyone = NativeHomeSearchSettings.items(hass: HomeAssistantSnapshot())
        #expect(!anyone.contains { $0.title == ConfigDashboardPage.devices.title })
        #expect(anyone.contains { $0.title == SettingsItem.servers.title })
        // Help opens the documentation in a browser, which a result cannot lead to.
        #expect(!anyone.contains { $0.title == SettingsItem.help.title })
    }

    @MainActor
    @Test func theIndexIsMadeAgainWhenWhatItFindsChanges() {
        let viewModel = NativeHomeViewModel(server: ServerFixture.standard)
        var sidebar: [DashboardSearchItem] = []
        viewModel.sidebarSearchItems = { sidebar }
        let before = NativeHomeSearchView.indexKey(viewModel: viewModel)
        #expect(NativeHomeSearchView.indexKey(viewModel: viewModel) == before)

        sidebar = [DashboardSearchItem(kind: .page, target: .page("/energy"), title: "Energy")]

        #expect(NativeHomeSearchView.indexKey(viewModel: viewModel) != before)
        let index = NativeHomeSearchView.index(viewModel: viewModel)
        #expect(index.contains { $0.title == "Energy" })
        #expect(index.contains { $0.title == SettingsItem.servers.title })
    }
}
