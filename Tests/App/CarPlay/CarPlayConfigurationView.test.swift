import GRDB
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Renders the CarPlay settings screen, pushed and presented modally, with every item kind and
/// with the add/edit toggle in both positions.
@Suite(.sharedState)
@MainActor
struct CarPlayConfigurationViewTests {
    private final class StubMagicItemProvider: MagicItemProviderProtocol {
        func loadInformation(completion: @escaping ([String: [HAAppEntity]]) -> Void) {
            completion([:])
        }

        func loadInformation() async -> [String: [HAAppEntity]] {
            [:]
        }

        func getInfo(for item: MagicItem) -> MagicItem.Info? {
            .init(id: item.id, name: item.id, iconName: "", customization: nil)
        }

        func getAreaName(for item: MagicItem) -> String? {
            nil
        }
    }

    private let items = [
        MagicItem(id: "light.kitchen", serverId: "s", type: .entity),
        MagicItem(id: "folder", serverId: "", type: .folder, displayText: "Garage", items: []),
        MagicItem(
            id: "prompt", serverId: "s", type: .assistPrompt, displayText: "Lights",
            assistPrompt: "Turn on the lights", assistPipelineId: ""
        ),
    ]

    private func seed(_ database: DatabaseQueue, _ config: CarPlayConfig) throws {
        try database.write { db in try config.insert(db) }
    }

    /// Runs `body` against an in-memory database seeded with `config`. The view model autosaves on
    /// an unstructured main-actor task that reads `Current.database` when it runs, so a test that
    /// changes a setting waits for that save to land in this database before `Current` is restored.
    private func withConfiguration(
        _ config: CarPlayConfig?,
        _ body: (DatabaseQueue) async throws -> Void
    ) async throws {
        let previousDatabase = Current.database
        let previousProvider = Current.magicItemProvider
        defer {
            Current.database = previousDatabase
            Current.magicItemProvider = previousProvider
        }
        let database = try CarPlayTestDatabase.make()
        if let config {
            try seed(database, config)
        }
        Current.database = { database }
        Current.magicItemProvider = { StubMagicItemProvider() }
        try await body(database)
    }

    private func storedConfig(_ database: DatabaseQueue) -> CarPlayConfig? {
        try? database.read { db in try CarPlayConfig.fetchOne(db) }
    }

    @Test func aModalPresentationLoadsTheStoredItems() async throws {
        try await withConfiguration(CarPlayConfig(quickAccessItems: items, quickAccessLayout: .list)) { database in
            let viewModel = CarPlayConfigurationViewModel()
            let host = CarPlaySwiftUIHost(CarPlayConfigurationView(needsNavigationStack: true, viewModel: viewModel))
            defer { host.close() }

            let loaded = await carPlayEventually { viewModel.config.quickAccessItems.count == 3 }
            try #require(loaded)
            #expect(viewModel.showAddEditButtons)
            host.layout()

            // What the add/edit toggle's binding does: SwiftUI controls don't expose accessibility
            // elements to activate in a hosted unit test, so the test drives the view model.
            viewModel.showAddEditButtons = false
            host.layout()
            #expect(!viewModel.showAddEditButtons)
            let saved = await carPlayEventually { storedConfig(database)?.showAddEditButtons == false }
            #expect(saved)
        }
    }

    @Test func aPushedScreenRendersTheDefaults() async throws {
        try await withConfiguration(nil) { _ in
            let viewModel = CarPlayConfigurationViewModel()
            // Changed before the screen loads, which doesn't autosave; loading the empty database
            // puts the setting back to its stored default.
            viewModel.showAddEditButtons = false
            let host = CarPlaySwiftUIHost(NavigationStack { CarPlayConfigurationView(viewModel: viewModel) })
            defer { host.close() }

            let loaded = await carPlayEventually { viewModel.config.showAddEditButtons == nil }
            #expect(loaded)
            #expect(viewModel.showAddEditButtons)
            #expect(viewModel.config.tabs == CarPlayConfig().tabs)
        }
    }

    // MARK: - Driving the screen

    private enum Sections {
        /// The layout picker, the Quick Access items and the add menu.
        static let items = 2
    }

    /// Runs `body` with no servers, so nothing the pushed editors load reaches the network.
    private func withoutServers(_ body: () async throws -> Void) async rethrows {
        let previousServers = Current.servers
        Current.servers = FakeServerManager(initial: 0)
        defer { Current.servers = previousServers }
        try await body()
    }

    /// Shows the screen pushed from a root list, the way Settings opens it, once its items loaded.
    private func showPushed(_ viewModel: CarPlayConfigurationViewModel) async throws -> SwiftUIScreenDriver {
        let driver = await SwiftUIScreenDriver.show(List {
            NavigationLink("CarPlay") { CarPlayConfigurationView(viewModel: viewModel) }
        })
        try await #require(driver.push(IndexPath(item: 0, section: 0)))
        return driver
    }

    /// The menu offering `title`, once the screen has laid it out.
    private func menu(containing title: String, in driver: SwiftUIScreenDriver) async -> UIButton? {
        let deadline = Date().addingTimeInterval(10)
        while Date() < deadline {
            for button in driver.menuButtonsInViewOrder {
                if await driver.menuItemTitles(of: button).contains(title) {
                    return button
                }
            }
            await driver.settle()
        }
        return nil
    }

    /// Each item row opens its editor, saving an edit stores it, and items can be reordered and deleted.
    @Test func itemRowsOpenTheirEditorsAndCanBeReorderedAndDeleted() async throws {
        try await withConfiguration(CarPlayConfig(quickAccessItems: items, quickAccessLayout: .list)) { database in
            try await withoutServers {
                let viewModel = CarPlayConfigurationViewModel()
                let driver = try await showPushed(viewModel)
                defer { driver.close() }
                await #expect(driver.waitUntil { viewModel.config.quickAccessItems.count == 3 })
                try #require(driver.rowCount(inSection: Sections.items) == 5)

                // The folder and the prompt open their own screens.
                for row in [2, 3] {
                    try await #require(driver.push(IndexPath(item: row, section: Sections.items)))
                    await driver.pop()
                }
                // The entity opens its customization, whose Edit saves the item back.
                try await #require(driver.push(IndexPath(item: 1, section: Sections.items)))
                try await #require(driver.tapBarButton(titled: L10n.MagicItem.edit))
                await #expect(driver.waitUntil { driver.depth == 2 })

                await driver.moveRow(
                    from: IndexPath(item: 1, section: Sections.items),
                    to: IndexPath(item: 3, section: Sections.items)
                )
                #expect(viewModel.config.quickAccessItems.map(\.id) == ["folder", "prompt", "light.kitchen"])

                try await #require(driver.swipeToDelete(IndexPath(item: 3, section: Sections.items)))
                #expect(viewModel.config.quickAccessItems.map(\.id) == ["folder", "prompt"])
                await #expect(driver.waitUntil { storedConfig(database)?.quickAccessItems.count == 2 })
            }
        }
    }

    /// The layout picker stores the chosen layout.
    @Test func theLayoutPickerStoresTheChoice() async throws {
        try await withConfiguration(CarPlayConfig(quickAccessItems: items, quickAccessLayout: .list)) { database in
            let viewModel = CarPlayConfigurationViewModel()
            let driver = try await showPushed(viewModel)
            defer { driver.close() }
            await #expect(driver.waitUntil { viewModel.config.quickAccessItems.count == 3 })

            let picker = try await #require(menu(containing: CarPlayQuickAccessLayout.grid.name, in: driver))
            try await #require(driver.chooseMenuItem(CarPlayQuickAccessLayout.grid.name, in: picker))
            #expect(viewModel.quickAccessLayout == .grid)
            await #expect(driver.waitUntil { storedConfig(database)?.quickAccessLayout == .grid })
        }
    }

    /// The add menu opens the picker for each item kind, and creates a folder with the typed name.
    @Test func theAddMenuOpensEachPickerAndCreatesFolders() async throws {
        try await withConfiguration(CarPlayConfig(quickAccessItems: [items[0]], quickAccessLayout: .list)) { _ in
            try await withoutServers {
                let viewModel = CarPlayConfigurationViewModel()
                let driver = try await showPushed(viewModel)
                defer { driver.close() }
                await #expect(driver.waitUntil { viewModel.config.quickAccessItems.count == 1 })

                let addFolder = L10n.Watch.Configuration.AddFolder.title
                let addMenu = try await #require(menu(containing: addFolder, in: driver))
                for title in [
                    L10n.MagicItem.ItemType.Entity.List.title,
                    L10n.Widgets.Action.Name.assist,
                    L10n.MagicItem.ItemType.AssistPrompt.title,
                ] {
                    try await #require(driver.chooseMenuItem(title, in: addMenu))
                    await #expect(driver.waitUntil { driver.presented != nil })
                    await driver.dismissPresented()
                }

                // Cancelling the folder sheet adds nothing; adding keeps the typed name.
                try await #require(driver.chooseMenuItem(addFolder, in: addMenu))
                await #expect(driver.waitUntil { driver.presented != nil })
                try await #require(driver.tapBarButton(titled: L10n.cancelLabel))
                await #expect(driver.waitUntil { driver.presented == nil })
                #expect(viewModel.config.quickAccessItems.count == 1)

                try await #require(driver.chooseMenuItem(addFolder, in: addMenu))
                await #expect(driver.waitUntil { driver.presented != nil })
                await driver.type("  Garage  ")
                try await #require(driver.tapBarButton(titled: addFolder))
                await #expect(driver.waitUntil { driver.presented == nil })
                #expect(viewModel.config.quickAccessItems.map(\.displayText) == [nil, "Garage"])
            }
        }
    }

    /// Runs `body` with one server on a closed loopback port whose two lights are in `database`.
    private func withLoopbackLights(
        in database: DatabaseQueue,
        _ body: (String) async throws -> Void
    ) async throws {
        let previousServers = Current.servers
        let servers = FakeServerManager(initial: 0)
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        let serverId = servers.add(identifier: .init(rawValue: UUID().uuidString), serverInfo: info)
            .identifier.rawValue
        Current.servers = servers
        defer { Current.servers = previousServers }
        try await database.write { db in
            for (entityId, name) in [("light.porch", "Porch"), ("light.desk", "Desk")] {
                try HAAppEntity(
                    id: ServerEntity.uniqueId(serverId: serverId, entityId: entityId),
                    entityId: entityId,
                    serverId: serverId,
                    domain: "light",
                    name: name,
                    icon: nil,
                    rawDeviceClass: nil
                ).insert(db)
            }
        }
        try await body(serverId)
    }

    /// Lights picked together in the entity sheet are all added to Quick Access.
    @Test func entitiesPickedTogetherAreAdded() async throws {
        try await withConfiguration(CarPlayConfig(quickAccessItems: [items[0]], quickAccessLayout: .list)) { database in
            try await withLoopbackLights(in: database) { serverId in
                let viewModel = CarPlayConfigurationViewModel()
                let driver = try await showPushed(viewModel)
                defer { driver.close() }
                await #expect(driver.waitUntil { viewModel.config.quickAccessItems.count == 1 })

                let entities = L10n.MagicItem.ItemType.Entity.List.title
                let found = await menu(containing: entities, in: driver)
                let addMenu = try #require(found)
                try await #require(driver.chooseMenuItem(entities, in: addMenu))
                await #expect(driver.waitUntil { driver.rows.filter { $0.section > 0 }.count == 2 })
                for row in driver.rows.filter({ $0.section > 0 }) {
                    await driver.tapRow(row)
                }
                let sheet = try #require(driver.presented?.view)
                try await #require(driver.tapButton(titled: L10n.EntityPicker.addSelected(2), in: sheet))
                await #expect(driver.waitUntil { viewModel.config.quickAccessItems.count == 3 })
                #expect(viewModel.config.quickAccessItems.dropFirst().allSatisfy { $0.serverId == serverId })
            }
        }
    }

    /// Assist opens the Assist settings, and confirming Reset deletes the configuration and closes
    /// the screen.
    @Test func resetDeletesTheConfigurationAndClosesTheScreen() async throws {
        try await withConfiguration(CarPlayConfig(quickAccessItems: items, quickAccessLayout: .list)) { database in
            try await withoutServers {
                let viewModel = CarPlayConfigurationViewModel()
                let driver = try await showPushed(viewModel)
                defer { driver.close() }
                await #expect(driver.waitUntil { viewModel.config.quickAccessItems.count == 3 })

                try await #require(driver.tapButton(titled: L10n.Assist.Settings.title))
                await #expect(driver.waitUntil { driver.presented != nil })
                await driver.dismissPresented()

                try await #require(driver.tapButton(titled: L10n.CarPlay.Debug.DeleteDb.Reset.title))
                await #expect(driver.waitUntil { driver.alert != nil })
                await driver.tapAlertButton(L10n.yesLabel)
                await #expect(driver.waitUntil { driver.depth == 1 })
                #expect(storedConfig(database) == nil)
            }
        }
    }

    /// A change that cannot be saved is reported in an alert.
    @Test func aChangeThatCannotBeSavedIsReported() async throws {
        let previousDatabase = Current.database
        let previousProvider = Current.magicItemProvider
        defer {
            Current.database = previousDatabase
            Current.magicItemProvider = previousProvider
        }
        let database = try CarPlayTestDatabase.broken()
        Current.database = { database }
        Current.magicItemProvider = { StubMagicItemProvider() }

        let viewModel = CarPlayConfigurationViewModel()
        let driver = await SwiftUIScreenDriver.show(CarPlayConfigurationView(viewModel: viewModel))
        defer { driver.close() }
        // Loading finds nothing to read and falls back to the defaults; the first change then saves.
        await driver.settle()
        viewModel.showAddEditButtons = false
        await #expect(driver.waitUntil { driver.alert != nil })
        #expect(driver.alert?.title == viewModel.errorMessage)
        await driver.tapAlertButton(L10n.okLabel)
    }
}
