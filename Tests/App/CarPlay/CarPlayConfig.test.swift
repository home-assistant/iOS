import Foundation
import GRDB
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
struct CarPlayConfigTests {
    @Test func validateCarPlayConfigScheme() async throws {
        let currentFileURL = URL(fileURLWithPath: #file)
        let directoryURL = currentFileURL.deletingLastPathComponent()
        let sqliteFileURL = directoryURL.appendingPathComponent("CarPlayConfigV1.sqlite")
        let database = try DatabaseQueue(path: sqliteFileURL.path)
        let carPlayConfig = try await database.read { db in
            try CarPlayConfig.fetchOne(db)
        }

        #expect(carPlayConfig?.id == "carplay-config", "CarPlay config id is wrong")
        #expect(carPlayConfig?.tabs == [
            .quickAccess,
            .areas,
            .domains,
        ], "CarPlay config tabs is wrong")
        #expect(carPlayConfig?.quickAccessItems == [
            .init(
                id: "script.new_script_2",
                serverId: "c4f59c50552e4aebbbaffd5754aa2e9f",
                type: .script,
                customization: .init(
                    iconColor: "00AEF8",
                    requiresConfirmation: true
                )
            ),
            .init(
                id: "script.new_script_5",
                serverId: "c4f59c50552e4aebbbaffd5754aa2e9f",
                type: .script,
                customization: .init(
                    iconColor: "00AEF8",
                    textColor: "#FFFFFFFF",
                    backgroundColor: "#000000FF",
                    requiresConfirmation: false
                )
            ),
        ], "CarPlay config has wrong items config")
        #expect(carPlayConfig?.quickAccessLayout == nil, "CarPlay config quick access layout should default to nil")
        #expect(
            carPlayConfig?.showAddEditButtons == nil,
            "CarPlay config showAddEditButtons should be nil when column is absent"
        )
        #expect(
            carPlayConfig?.tabFolders == nil,
            "CarPlay config tabFolders should be nil when column is absent"
        )
        #expect(
            carPlayConfig?.resolvedShowAddEditButtons == true,
            "CarPlay config should show Add/Edit buttons by default"
        )
    }

    @Test func showAddEditButtonsDefaultsToVisible() {
        #expect(CarPlayConfig().showAddEditButtons == nil)
        #expect(CarPlayConfig().resolvedShowAddEditButtons == true)
        #expect(CarPlayConfig(showAddEditButtons: false).resolvedShowAddEditButtons == false)
        #expect(CarPlayConfig(showAddEditButtons: true).resolvedShowAddEditButtons == true)
    }

    @Test func carPlayTabRawValueRoundTrip() {
        #expect(CarPlayTab(rawValue: "quickAccess") == .quickAccess)
        #expect(CarPlayTab(rawValue: "areas") == .areas)
        #expect(CarPlayTab(rawValue: "domains") == .domains)
        #expect(CarPlayTab(rawValue: "cameras") == .cameras)
        #expect(CarPlayTab(rawValue: "settings") == .settings)
        #expect(CarPlayTab(rawValue: "folder:abc") == .folder(folderId: "abc"))
        #expect(CarPlayTab(rawValue: "bogus") == nil)
        #expect(CarPlayTab.folder(folderId: "abc").rawValue == "folder:abc")
        #expect(CarPlayTab.folder(folderId: "abc").folderId == "abc")
        #expect(CarPlayTab.quickAccess.folderId == nil)
    }

    @Test func carPlayTabCodableKeepsLegacyStringEncoding() throws {
        // Configs persisted before folder tabs existed encode tabs as plain strings.
        let legacyJSON = Data(#"["quickAccess","areas","settings"]"#.utf8)
        let decoded = try JSONDecoder().decode([CarPlayTab].self, from: legacyJSON)
        #expect(decoded == [.quickAccess, .areas, .settings])

        let tabs: [CarPlayTab] = [.quickAccess, .folder(folderId: "abc"), .settings]
        let encoded = try JSONEncoder().encode(tabs)
        #expect(String(data: encoded, encoding: .utf8) == #"["quickAccess","folder:abc","settings"]"#)
        let roundTripped = try JSONDecoder().decode([CarPlayTab].self, from: encoded)
        #expect(roundTripped == tabs)
    }

    @Test func folderHelpersResolveFoldersAndNames() {
        let folder = MagicItem(id: "folder-1", serverId: "", type: .folder, displayText: "Garage", items: [])
        let config = CarPlayConfig(
            tabs: [.quickAccess, .folder(folderId: "folder-1")],
            quickAccessItems: [folder]
        )
        #expect(config.folders == [folder])
        #expect(config.folder(withId: "folder-1")?.id == "folder-1")
        #expect(config.folder(withId: "missing") == nil)
        #expect(config.name(for: .folder(folderId: "folder-1")) == "Garage")
        #expect(config.name(for: .folder(folderId: "missing")) == CarPlayTab.folder(folderId: "missing").name)
        #expect(config.name(for: .quickAccess) == CarPlayTab.quickAccess.name)
    }

    @Test func tabOnlyFoldersResolveLikeQuickAccessFolders() {
        let quickAccessFolder = MagicItem(id: "qa-folder", serverId: "", type: .folder, displayText: "Garage")
        let tabFolder = MagicItem(id: "tab-folder", serverId: "", type: .folder, displayText: "Commute")
        let config = CarPlayConfig(
            tabs: [.quickAccess, .folder(folderId: "tab-folder")],
            quickAccessItems: [quickAccessFolder],
            tabFolders: [tabFolder]
        )
        // Tab-only folders resolve for tabs, but stay out of the Quick Access folder list.
        #expect(config.folders == [quickAccessFolder])
        #expect(config.allFolders == [quickAccessFolder, tabFolder])
        #expect(config.folder(withId: "tab-folder")?.id == "tab-folder")
        #expect(config.name(for: .folder(folderId: "tab-folder")) == "Commute")
    }

    @Test func mutateFolderFindsFoldersInBothCollections() {
        var config = CarPlayConfig(
            quickAccessItems: [MagicItem(id: "qa-folder", serverId: "", type: .folder, items: [])],
            tabFolders: [MagicItem(id: "tab-folder", serverId: "", type: .folder, items: [])]
        )
        let child = MagicItem(id: "light.kitchen", serverId: "s1", type: .entity)

        let foundQuickAccessFolder = config.mutateFolder(withId: "qa-folder") { folder in
            folder.items = [child]
        }
        let foundTabFolder = config.mutateFolder(withId: "tab-folder") { folder in
            folder.items = [child]
        }
        let foundMissingFolder = config.mutateFolder(withId: "missing") { _ in }

        #expect(foundQuickAccessFolder)
        #expect(foundTabFolder)
        #expect(foundMissingFolder == false)
        #expect(config.folder(withId: "qa-folder")?.items?.count == 1)
        #expect(config.folder(withId: "tab-folder")?.items?.count == 1)
    }

    @Test func anExplicitLayoutWinsOverTheDefault() {
        #expect(CarPlayConfig(quickAccessLayout: .list).resolvedQuickAccessLayout == .list)
        #expect(CarPlayConfig(quickAccessLayout: .grid, showAddEditButtons: false).resolvedQuickAccessLayout == .grid)
    }

    @Test func builtInTabsAreTheOnlyCasesAndEachHasAName() {
        #expect(CarPlayTab.allCases == [.home, .quickAccess, .areas, .domains, .cameras, .settings])
        #expect(CarPlayTab.domains.name == L10n.CarPlay.Navigation.Tab.domains)
        #expect(Set(CarPlayTab.allCases.map(\.name)).count == 6)
    }

    @Test func theHomeDashboardIsTheFirstTabUntilTheUserConfiguresThem() {
        #expect(CarPlayConfig().tabs == [.home, .quickAccess, .settings])
        #expect(CarPlayTab.home.name == L10n.CarPlay.Navigation.Tab.home)
    }

    @Test func outsideTestFlightThereIsNoHomeDashboardAndTheAreasHaveTheirTab() {
        Current.isTestFlight = false

        #expect(CarPlayConfig().tabs == [.quickAccess, .areas, .settings])
        #expect(!CarPlayTab.allCases.contains(.home))
        #expect(!CarPlayTab.home.isAvailable)
        #expect(!CarPlayTab.dashboard(CarPlayDashboardTab(serverId: "server", path: "home")).isAvailable)
        #expect(CarPlayTab.dashboard(CarPlayDashboardTab(serverId: "server", path: "lovelace")).isAvailable)
    }

    @Test func theDefaultTabsReplaceOnesThatAreAllUnavailable() {
        Current.isTestFlight = false

        #expect(CarPlayConfig(tabs: [.home, .cameras]).availableTabs == [.quickAccess, .areas, .settings])
        #expect(CarPlayConfig(tabs: [.cameras, .domains]).availableTabs == [.domains])
        #expect(CarPlayConfig(tabs: []).availableTabs.isEmpty)
    }

    @Test func outsideTestFlightThereIsNoCamerasTab() {
        #expect(CarPlayTab.cameras.isAvailable)
        Current.isTestFlight = false

        #expect(!CarPlayTab.cameras.isAvailable)
        #expect(!CarPlayTab.allCases.contains(.cameras))
    }

    @Test(arguments: [
        (CarPlayTab.home, "dashboard:|home"),
        (.dashboard(CarPlayDashboardTab(serverId: "server", path: "lovelace")), "dashboard:server|lovelace"),
        (.dashboard(CarPlayDashboardTab(serverId: "server", path: "a|b")), "dashboard:server|a|b"),
    ])
    func dashboardTabsAreStoredWithTheirServerAndPath(tab: CarPlayTab, rawValue: String) {
        #expect(tab.rawValue == rawValue)
        #expect(CarPlayTab(rawValue: rawValue) == tab)
    }

    @Test(arguments: ["dashboard:", "dashboard:server", "dashboard:server|"])
    func aDashboardTabWithoutAPathIsNotRead(rawValue: String) {
        #expect(CarPlayTab(rawValue: rawValue) == nil)
    }

    @Test func decodingAnUnknownTabFails() {
        let data = Data(#"["quickAccess", "nonsense"]"#.utf8)
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode([CarPlayTab].self, from: data)
        }
    }
}
