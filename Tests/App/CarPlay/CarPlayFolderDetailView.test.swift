import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Renders a CarPlay folder's item list with each row kind, and a folder id that no longer exists.
@Suite(.sharedState)
@MainActor
struct CarPlayFolderDetailViewTests {
    @Test func rendersEveryRowKind() throws {
        let viewModel = CarPlayConfigurationViewModel()
        viewModel.addFolder(named: "Garage")
        let folderId = try #require(viewModel.config.quickAccessItems.first?.id)
        viewModel.addItemToFolder(folderId: folderId, item: MagicItem(id: "light.a", serverId: "s", type: .entity))
        viewModel.addItemToFolder(folderId: folderId, item: MagicItem(
            id: "prompt", serverId: "s", type: .assistPrompt, displayText: "Lights",
            assistPrompt: "Turn on the lights", assistPipelineId: ""
        ))

        let host = CarPlaySwiftUIHost(NavigationStack {
            CarPlayFolderDetailView(folderId: folderId, viewModel: viewModel)
        })
        defer { host.close() }

        #expect(viewModel.config.folder(withId: folderId)?.items?.count == 2)
    }

    @Test func aMissingFolderRendersEmpty() {
        let viewModel = CarPlayConfigurationViewModel()
        let host = CarPlaySwiftUIHost(NavigationStack {
            CarPlayFolderDetailView(folderId: "gone", viewModel: viewModel)
        })
        defer { host.close() }

        #expect(viewModel.config.folder(withId: "gone") == nil)
    }

    // MARK: - Driving the screen

    private func folderWithItems() throws -> (CarPlayConfigurationViewModel, String) {
        let viewModel = CarPlayConfigurationViewModel()
        viewModel.addFolder(named: "Garage")
        let folderId = try #require(viewModel.config.quickAccessItems.first?.id)
        viewModel.addItemToFolder(folderId: folderId, item: MagicItem(id: "light.a", serverId: "s", type: .entity))
        viewModel.addItemToFolder(folderId: folderId, item: MagicItem(id: "light.b", serverId: "s", type: .entity))
        viewModel.addItemToFolder(folderId: folderId, item: MagicItem(
            id: "prompt", serverId: "s", type: .assistPrompt, displayText: "Lights",
            assistPrompt: "Turn on the lights", assistPipelineId: ""
        ))
        return (viewModel, folderId)
    }

    private func itemIds(_ viewModel: CarPlayConfigurationViewModel, _ folderId: String) -> [String] {
        viewModel.config.folder(withId: folderId)?.items?.map(\.id) ?? []
    }

    /// Rows open their editors and saving an edit stores it in the folder; items can be reordered
    /// and deleted.
    @Test func rowsOpenTheirEditorsAndCanBeReorderedAndDeleted() async throws {
        let previousServers = Current.servers
        Current.servers = FakeServerManager(initial: 0)
        defer { Current.servers = previousServers }
        let (viewModel, folderId) = try folderWithItems()
        let driver = await SwiftUIScreenDriver.show(CarPlayFolderDetailView(folderId: folderId, viewModel: viewModel))
        defer { driver.close() }
        // Three items and the add menu.
        try #require(driver.rowCount(inSection: 0) == 4)

        try await #require(driver.push(IndexPath(item: 2, section: 0)))
        await driver.pop()
        try await #require(driver.push(IndexPath(item: 0, section: 0)))
        try await #require(driver.tapBarButton(titled: L10n.MagicItem.edit))
        await #expect(driver.waitUntil { driver.depth == 1 })

        await driver.moveRow(from: IndexPath(item: 0, section: 0), to: IndexPath(item: 1, section: 0))
        #expect(itemIds(viewModel, folderId) == ["light.b", "light.a", "prompt"])

        try await #require(driver.swipeToDelete(IndexPath(item: 2, section: 0)))
        #expect(itemIds(viewModel, folderId) == ["light.b", "light.a"])
    }

    /// The add menu opens the picker for each item kind; the gear edits the folder and saves it.
    @Test func addMenuAndFolderSettingsOpenTheirSheets() async throws {
        let previousServers = Current.servers
        Current.servers = FakeServerManager(initial: 0)
        defer { Current.servers = previousServers }
        let (viewModel, folderId) = try folderWithItems()
        let driver = await SwiftUIScreenDriver.show(CarPlayFolderDetailView(folderId: folderId, viewModel: viewModel))
        defer { driver.close() }

        let addMenu = try #require(driver.menuButtonsInViewOrder.last)
        let titles = await driver.menuItemTitles(of: addMenu)
        #expect(!titles.contains(L10n.Watch.Configuration.AddFolder.title))
        for title in [
            L10n.MagicItem.ItemType.Entity.List.title,
            L10n.Widgets.Action.Name.assist,
            L10n.MagicItem.ItemType.AssistPrompt.title,
        ] {
            try await #require(driver.chooseMenuItem(title, in: addMenu))
            await #expect(driver.waitUntil { driver.presented != nil })
            await driver.dismissPresented()
        }

        await driver.tapBarButton(0)
        await #expect(driver.waitUntil { driver.presented != nil })
        try await #require(driver.tapBarButton(titled: L10n.saveLabel))
        await #expect(driver.waitUntil { driver.presented == nil })
        #expect(viewModel.config.folder(withId: folderId)?.displayText == "Garage")
    }

    /// Lights picked together in the folder's entity sheet are all added to the folder.
    @Test func entitiesPickedTogetherAreAddedToTheFolder() async throws {
        let previousServers = Current.servers
        let previousDatabase = Current.database
        defer {
            Current.servers = previousServers
            Current.database = previousDatabase
        }
        let database = try CarPlayTestDatabase.make()
        Current.database = { database }
        let servers = FakeServerManager(initial: 0)
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        let serverId = servers.add(identifier: .init(rawValue: UUID().uuidString), serverInfo: info)
            .identifier.rawValue
        Current.servers = servers
        try await database.write { db in
            for entityId in ["light.porch", "light.desk"] {
                try HAAppEntity(
                    id: ServerEntity.uniqueId(serverId: serverId, entityId: entityId),
                    entityId: entityId,
                    serverId: serverId,
                    domain: "light",
                    name: entityId,
                    icon: nil,
                    rawDeviceClass: nil
                ).insert(db)
            }
        }
        let (viewModel, folderId) = try folderWithItems()
        let driver = await SwiftUIScreenDriver.show(CarPlayFolderDetailView(folderId: folderId, viewModel: viewModel))
        defer { driver.close() }

        let addMenu = try #require(driver.menuButtonsInViewOrder.last)
        try await #require(driver.chooseMenuItem(L10n.MagicItem.ItemType.Entity.List.title, in: addMenu))
        await #expect(driver.waitUntil { driver.rows.filter { $0.section > 0 }.count == 2 })
        for row in driver.rows.filter({ $0.section > 0 }) {
            await driver.tapRow(row)
        }
        let sheet = try #require(driver.presented?.view)
        try await #require(driver.tapButton(titled: L10n.EntityPicker.addSelected(2), in: sheet))
        await #expect(driver.waitUntil { itemIds(viewModel, folderId).count == 5 })
        #expect(itemIds(viewModel, folderId).suffix(2).sorted() == ["light.desk", "light.porch"])
    }
}
