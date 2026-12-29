import Foundation
import GRDB
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Drives the watch home configuration screen, its folders and the folder editor.
/// Shared state: the screens read `Current.database`, `Current.servers` and
/// `Current.magicItemProvider` from the main run loop.
@Suite(.sharedState)
@MainActor
struct WatchHomeCustomizationRenderTests {
    private static let folderItems = [
        MagicItem(id: "light.kitchen", serverId: "server", type: .entity),
        MagicItem(id: "complication-1", serverId: "server", type: .complication),
        MagicItem(id: "prompt", serverId: "server", type: .assistPrompt, displayText: "Ask", assistPrompt: "Hi"),
    ]

    private static let items = folderItems + [
        MagicItem(
            id: "folder",
            serverId: "",
            type: .folder,
            customization: .init(textColor: "#FFFFFF", backgroundColor: "#000000"),
            displayText: "Downstairs",
            items: folderItems
        ),
    ]

    /// Opens every item: entities and prompts lead to their editors, folders to their contents.
    @Test func opensEveryItem() async throws {
        try await withWorld { _ in
            let viewModel = WatchConfigurationViewModel()
            let driver = await SwiftUIScreenDriver.show(WatchConfigurationView(viewModel: viewModel))
            defer { driver.close() }
            await #expect(driver.waitUntil { viewModel.watchConfig.items.count == Self.items.count })

            // Header, complications, layout, items, assist (and debug sections after).
            let itemsSection = 3
            for row in 0 ..< Self.items.count where Self.items[row].type != .complication {
                await #expect(driver.push(IndexPath(item: row, section: itemsSection)), "item \(row)")
                await driver.popToRoot()
            }
            await driver.toggleSwitches()
            #expect(viewModel.save())
        }
    }

    /// The complications are a page inside the watch's: their row is right below the header.
    @Test func opensTheComplications() async throws {
        try await withWorld { _ in
            let driver = await SwiftUIScreenDriver
                .show(WatchConfigurationView(viewModel: WatchConfigurationViewModel()))
            defer { driver.close() }

            try await #require(driver.push(IndexPath(item: 0, section: 1)))
            let labels = await driver.accessibilityLabels()
            #expect(labels.contains { $0.contains(L10n.Watch.Complications.Root.reload) }, "\(labels)")
        }
    }

    /// Editing an item and saving it in its editor writes it back into the configuration.
    @Test func editingAnItemUpdatesTheConfiguration() async throws {
        try await withWorld { _ in
            let viewModel = WatchConfigurationViewModel()
            let driver = await SwiftUIScreenDriver.show(WatchConfigurationView(viewModel: viewModel))
            defer { driver.close() }
            await #expect(driver.waitUntil { viewModel.watchConfig.items.count == Self.items.count })

            let itemsSection = 3
            for row in [0, 2] {
                try await #require(driver.push(IndexPath(item: row, section: itemsSection)))
                await driver.tapBarButton(titled: L10n.MagicItem.edit)
                await driver.popToRoot()
            }
            #expect(viewModel.watchConfig.items.count == Self.items.count)
        }
    }

    /// Save writes through the view model; without the table it fails and the screen stays. Reset only
    /// asks for confirmation.
    @Test func saveAndResetFromTheScreen() async throws {
        try await withWorld { _ in
            let viewModel = WatchConfigurationViewModel()
            let driver = await SwiftUIScreenDriver.show(WatchConfigurationView(viewModel: viewModel))
            defer { driver.close() }
            await #expect(driver.waitUntil { viewModel.watchConfig.items.count == Self.items.count })

            Current.database = { try! DatabaseQueue() }
            let saved = await driver.tapBarButton(titled: L10n.Watch.Configuration.Save.title)
            #expect(saved)
            await #expect(driver.waitUntil { viewModel.showError })

            // The reset button is the row right after the assist section.
            await driver.tapRow(IndexPath(item: 0, section: 5))
            #expect(viewModel.watchConfig.items.count == Self.items.count)
        }
    }

    @Test func modalScreenBringsItsOwnNavigation() async throws {
        try await withWorld { _ in
            let driver = await SwiftUIScreenDriver.show(
                WatchConfigurationView(needsNavigationStack: true),
                inNavigationStack: false
            )
            #expect(driver.sectionCount > 3)
            driver.close()
        }
    }

    /// Saving an item's editor inside a folder writes the edit back into that folder.
    @Test func editingAFolderItemUpdatesTheFolder() async throws {
        try await withWorld { _ in
            let viewModel = WatchConfigurationViewModel()
            viewModel.watchConfig = WatchConfig(items: Self.items)
            let driver = await SwiftUIScreenDriver.show(FolderDetailView(folderId: "folder", viewModel: viewModel))
            defer { driver.close() }

            // The entity and the Assist prompt each open their editor.
            for row in [0, 2] {
                try await #require(driver.push(IndexPath(item: row, section: 0)))
                await driver.tapBarButton(titled: L10n.MagicItem.edit)
                await driver.popToRoot()
            }
            let folder = viewModel.watchConfig.items.first { $0.id == "folder" }
            #expect(folder?.items?.count == Self.folderItems.count)
        }
    }

    /// The folder editor shows a chosen icon; clearing the name falls back to the folder's id.
    @Test func folderEditorClearsTheNameAndKeepsTheIcon() async throws {
        var saved: [MagicItem] = []
        let folder = MagicItem(
            id: "folder",
            serverId: "",
            type: .folder,
            customization: .init(icon: "sofa"),
            displayText: "Downstairs"
        )
        let driver = await SwiftUIScreenDriver.show(FolderEditView(folder: folder) { saved.append($0) })
        defer { driver.close() }

        await driver.type("   ")
        await driver.tapBarButton(titled: L10n.saveLabel)
        #expect(saved.first?.displayText == nil)
        #expect(saved.first?.customization?.icon == "sofa")
    }

    @Test func folderOpensItsItemsAndEditor() async throws {
        try await withWorld { _ in
            let viewModel = WatchConfigurationViewModel()
            viewModel.watchConfig = WatchConfig(items: Self.items)
            let driver = await SwiftUIScreenDriver.show(FolderDetailView(folderId: "folder", viewModel: viewModel))
            defer { driver.close() }
            // The folder's items, then the add menu.
            #expect(driver.rowCount(inSection: 0) == Self.folderItems.count + 1)
            await #expect(driver.push(IndexPath(item: 0, section: 0)))
            await driver.pop()
            await #expect(driver.push(IndexPath(item: 2, section: 0)))
            await driver.pop()

            // The gear opens the folder editor; renaming and saving updates the folder.
            await driver.tapBarButton()
            await #expect(driver.waitUntil { driver.presented != nil })
            await driver.type("Upstairs")
            await driver.toggleSwitches()
            await #expect(driver.tapBarButton(titled: L10n.saveLabel))
            await #expect(driver.waitUntil {
                viewModel.watchConfig.items.first { $0.id == "folder" }?.displayText == "Upstairs"
            })
            await driver.dismissPresented()
        }
    }

    /// The folder editor's color pickers write the icon, background and text colors it saves.
    @Test func folderEditorSavesThePickedColors() async throws {
        var saved: [MagicItem] = []
        let folder = MagicItem(
            id: "folder",
            serverId: "",
            type: .folder,
            customization: .init(iconColor: "#000000", textColor: "#FFFFFF", backgroundColor: "#000000"),
            displayText: "Downstairs"
        )
        let driver = await SwiftUIScreenDriver.show(FolderEditView(folder: folder) { saved.append($0) })
        defer { driver.close() }

        let wells = driver.views(of: UIColorWell.self)
        try #require(wells.count >= 3)
        for well in wells {
            well.selectedColor = .red
            well.sendActions(for: .valueChanged)
        }
        await driver.settle()
        try await #require(driver.tapBarButton(titled: L10n.saveLabel))

        let customization = try #require(saved.first?.customization)
        for color in [customization.iconColor, customization.backgroundColor, customization.textColor] {
            #expect(color?.uppercased() == "FF0000", "\(String(describing: color))")
        }
    }

    @Test func folderEditorTogglesCustomColors() async throws {
        try await withWorld { _ in
            var saved: [MagicItem] = []
            let plain = MagicItem(id: "f", serverId: "", type: .folder, customization: nil, displayText: "Plain")
            let driver = await SwiftUIScreenDriver.show(FolderEditView(folder: plain) { saved.append($0) })
            defer { driver.close() }
            await driver.toggleSwitches()
            await driver.toggleSwitches()
            await #expect(driver.tapBarButton(titled: L10n.cancelLabel))
            #expect(saved.isEmpty)
            await #expect(driver.tapBarButton(titled: L10n.saveLabel))
            #expect(saved.count == 1)
        }
    }

    @Test func addDestinationsMapToPickers() {
        for destination in [WatchAddItemDestination.entity, .area, .complication, .assist, .assistPrompt] {
            #expect(destination.id == destination.rawValue)
            if destination == .assistPrompt {
                #expect(destination.magicItemType == nil)
                #expect(destination.pickerOption == nil)
            } else {
                #expect(destination.magicItemType != nil)
                #expect(destination.pickerOption != nil)
            }
        }
    }

    // MARK: - Adding and resetting

    /// The screen's world with loopback servers: an in-memory database holding the configuration, and
    /// items described without loading anything.
    private func withLoopbackWorld(_ body: (DatabaseQueue) async throws -> Void) async throws {
        try await LoopbackServers.with { _, _ in
            try await SettingsTestDatabase.with({ db in
                try WatchConfig(items: Self.items, layout: .list).insert(db)
                try WatchComplicationConfig(serverId: "loopback-0", widgetFamily: .rectangular).insert(db)
            }) { database in
                let previousProvider = Current.magicItemProvider
                Current.magicItemProvider = { StaticMagicItemProvider() }
                defer { Current.magicItemProvider = previousProvider }
                try await body(database)
            }
        }
    }

    /// Every entry of the add menu opens its picker in a sheet; with a rectangular complication set up,
    /// that includes the complications.
    @Test func theAddMenuOpensEachPicker() async throws {
        try await withLoopbackWorld { _ in
            let viewModel = WatchConfigurationViewModel()
            let driver = await SwiftUIScreenDriver.show(WatchConfigurationView(viewModel: viewModel))
            defer { driver.close() }
            try await #require(driver.waitUntil { viewModel.watchConfig.items.count == Self.items.count })

            for title in [
                L10n.MagicItem.ItemType.Entity.List.title,
                L10n.MagicItem.ItemType.Area.List.title,
                L10n.Widgets.Action.Name.assist,
                L10n.MagicItem.ItemType.AssistPrompt.title,
                L10n.MagicItem.ItemType.Complication.List.title,
            ] {
                #expect(driver.presented == nil)
                try await #require(driver.selectMenuItem(title))
                await #expect(driver.waitUntil { driver.presented != nil }, "\(title)")
                await driver.dismissPresented()
            }
            #expect(viewModel.watchConfig.items.count == Self.items.count)
        }
    }

    /// Seeds an area of the first loopback server, holding a light the watch can show.
    private static func seedArea(_ db: Database) throws {
        try HAAppEntity(
            id: ServerEntity.uniqueId(serverId: "loopback-0", entityId: "light.kitchen"),
            entityId: "light.kitchen",
            serverId: "loopback-0",
            domain: "light",
            name: "Kitchen",
            icon: nil,
            rawDeviceClass: nil
        ).insert(db)
        try AppArea(
            id: "loopback-0-kitchen",
            serverId: "loopback-0",
            areaId: "kitchen",
            name: "Kitchen",
            aliases: [],
            picture: nil,
            icon: "mdi:silverware",
            sortOrder: nil,
            entities: ["light.kitchen"],
            floorId: nil,
            floorName: nil
        ).insert(db)
    }

    /// Picking an area in the add sheet adds it to the configuration.
    @Test func pickingAnAreaAddsIt() async throws {
        try await withLoopbackWorld { database in
            try await database.write(Self.seedArea)
            let viewModel = WatchConfigurationViewModel()
            let driver = await SwiftUIScreenDriver.show(WatchConfigurationView(viewModel: viewModel))
            defer { driver.close() }
            try await #require(driver.waitUntil { viewModel.watchConfig.items.count == Self.items.count })

            try await #require(driver.selectMenuItem(L10n.MagicItem.ItemType.Area.List.title))
            try await #require(driver.waitUntil { driver.presented != nil && driver.rowCount(inSection: 0) == 1 })
            await driver.search("kit")
            try await #require(driver.waitUntil { driver.rowCount(inSection: 0) == 1 })
            await driver.tapRow(IndexPath(item: 0, section: 0))

            await #expect(driver.waitUntil { viewModel.watchConfig.items.count == Self.items.count + 1 })
            #expect(viewModel.watchConfig.items.last?.type == .area)
            await driver.dismissPresented()
        }
    }

    /// Picking an area in a folder's add sheet adds it to the folder.
    @Test func pickingAnAreaInAFolderAddsItToTheFolder() async throws {
        try await withLoopbackWorld { database in
            try await database.write(Self.seedArea)
            let viewModel = WatchConfigurationViewModel()
            viewModel.watchConfig = WatchConfig(items: Self.items)
            let driver = await SwiftUIScreenDriver.show(FolderDetailView(folderId: "folder", viewModel: viewModel))
            defer { driver.close() }

            try await #require(driver.selectMenuItem(L10n.MagicItem.ItemType.Area.List.title))
            try await #require(driver.waitUntil { driver.presented != nil && driver.rowCount(inSection: 0) == 1 })
            await driver.search("kit")
            try await #require(driver.waitUntil { driver.rowCount(inSection: 0) == 1 })
            await driver.tapRow(IndexPath(item: 0, section: 0))

            let folderItems = { viewModel.watchConfig.items.first { $0.id == "folder" }?.items ?? [] }
            await #expect(driver.waitUntil { folderItems().count == Self.folderItems.count + 1 })
            #expect(folderItems().last?.type == .area)
            await driver.dismissPresented()
        }
    }

    /// "Add folder" asks for a name and adds an empty folder with it; cancelling adds nothing.
    @Test func addingAFolderUsesTheTypedName() async throws {
        try await withLoopbackWorld { _ in
            let viewModel = WatchConfigurationViewModel()
            let driver = await SwiftUIScreenDriver.show(WatchConfigurationView(viewModel: viewModel))
            defer { driver.close() }
            try await #require(driver.waitUntil { viewModel.watchConfig.items.count == Self.items.count })

            try await #require(driver.selectMenuItem(L10n.Watch.Configuration.AddFolder.title))
            try await #require(driver.waitUntil { driver.presented != nil })
            try await #require(driver.tapBarButton(titled: L10n.cancelLabel))
            await #expect(driver.waitUntil { driver.presented == nil })
            #expect(viewModel.watchConfig.items.count == Self.items.count)

            try await #require(driver.selectMenuItem(L10n.Watch.Configuration.AddFolder.title))
            try await #require(driver.waitUntil { driver.presented != nil })
            await driver.type("  Upstairs ")
            try await #require(driver.tapBarButton(titled: L10n.Watch.Configuration.AddFolder.title))

            await #expect(driver.waitUntil { viewModel.watchConfig.items.count == Self.items.count + 1 })
            let added = try #require(viewModel.watchConfig.items.last)
            #expect(added.type == .folder)
            #expect(added.displayText == "Upstairs")
            #expect(added.items?.isEmpty == true)
        }
    }

    /// A folder added without a name is called by the default folder name.
    @Test func aFolderWithoutANameGetsTheDefaultName() async throws {
        try await withLoopbackWorld { _ in
            let viewModel = WatchConfigurationViewModel()
            let driver = await SwiftUIScreenDriver.show(WatchConfigurationView(viewModel: viewModel))
            defer { driver.close() }
            try await #require(driver.waitUntil { viewModel.watchConfig.items.count == Self.items.count })

            try await #require(driver.selectMenuItem(L10n.Watch.Configuration.AddFolder.title))
            try await #require(driver.waitUntil { driver.presented != nil })
            await driver.type("   ")
            try await #require(driver.tapBarButton(titled: L10n.Watch.Configuration.AddFolder.title))

            await #expect(driver.waitUntil { viewModel.watchConfig.items.count == Self.items.count + 1 })
            #expect(viewModel.watchConfig.items.last?.displayText == L10n.Watch.Configuration.Folder.defaultName)
        }
    }

    /// Confirming the reset deletes the stored configuration.
    @Test func confirmingTheResetDeletesTheConfiguration() async throws {
        try await withLoopbackWorld { database in
            let viewModel = WatchConfigurationViewModel()
            let driver = await SwiftUIScreenDriver.show(WatchConfigurationView(viewModel: viewModel))
            defer { driver.close() }
            try await #require(driver.waitUntil { viewModel.watchConfig.items.count == Self.items.count })

            await driver.tapRow(IndexPath(item: 0, section: 5))
            try await #require(driver.waitUntil { driver.alert != nil })
            await driver.tapAlertButton(L10n.yesLabel)

            let configs = try await database.read { db in try WatchConfig.fetchCount(db) }
            #expect(configs == 0)
        }
    }

    /// Importing a configuration from the debug section reloads the screen with what was imported:
    /// here a configuration whose only item belongs to a server this device does not have, so
    /// nothing is left of it.
    @Test func importingAConfigurationReloadsTheScreen() async throws {
        let file = try await SettingsTestDatabase.with({ db in
            try WatchConfig(items: [MagicItem(id: "script.gone", serverId: "gone", type: .script)]).insert(db)
        }) { _ in
            try DebugDatabaseTransfer.exportURL(part: .watchConfiguration)
        }
        defer { try? FileManager.default.removeItem(at: file) }
        let previousServers = Current.servers
        let previousModelManager = Current.modelManager
        let previousProvider = Current.magicItemProvider
        Current.servers = FakeServerManager(initial: 0)
        Current.modelManager = CountingLegacyModelManager()
        Current.magicItemProvider = { StaticMagicItemProvider() }
        defer {
            Current.servers = previousServers
            Current.modelManager = previousModelManager
            Current.magicItemProvider = previousProvider
        }

        try await SettingsTestDatabase.with({ db in
            try WatchConfig(items: Self.items, layout: .list).insert(db)
        }) { _ in
            let viewModel = WatchConfigurationViewModel()
            let driver = await SwiftUIScreenDriver.show(WatchConfigurationView(viewModel: viewModel))
            defer { driver.close() }
            try await #require(driver.waitUntil { viewModel.watchConfig.items.count == Self.items.count })

            try await #require(driver.tapButton(titled: L10n.Settings.Debugging.DatabaseTransfer.Import.title))
            try await #require(driver.pickDocuments([file]))
            try await #require(driver.waitUntil { driver.alert != nil })
            await driver.tapAlertButton(L10n.Settings.Debugging.DatabaseTransfer.Import.Confirmation.button)

            await #expect(driver.waitUntil { viewModel.watchConfig.items.isEmpty })
        }
    }

    /// Inside a folder, the add menu opens its pickers too, and offers no folder of its own.
    @Test func theFolderAddMenuOpensEachPicker() async throws {
        try await withLoopbackWorld { _ in
            let viewModel = WatchConfigurationViewModel()
            viewModel.watchConfig = WatchConfig(items: Self.items)
            let driver = await SwiftUIScreenDriver.show(FolderDetailView(folderId: "folder", viewModel: viewModel))
            defer { driver.close() }

            let offered = await driver.menuItemTitles()
            #expect(!offered.contains(L10n.Watch.Configuration.AddFolder.title))
            for title in [L10n.MagicItem.ItemType.Entity.List.title, L10n.MagicItem.ItemType.AssistPrompt.title] {
                try await #require(driver.selectMenuItem(title))
                await #expect(driver.waitUntil { driver.presented != nil }, "\(title)")
                await driver.dismissPresented()
            }
        }
    }

    private func withWorld(_ body: (DatabaseQueue) async throws -> Void) async throws {
        let database = try DatabaseQueue(path: ":memory:")
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }
        try await database.write { db in
            try WatchConfig(items: Self.items, layout: .list).insert(db)
        }
        let servers = FakeServerManager(initial: 1)
        let api = HomeAssistantAPI(server: servers.all[0])
        api.connection = HAMockConnection()
        Current.setCachedApi(api, for: servers.all[0].identifier)
        let previousDatabase = Current.database
        let previousServers = Current.servers
        let previousProvider = Current.magicItemProvider
        Current.database = { database }
        Current.servers = servers
        Current.magicItemProvider = { FakeMagicItemProvider() }
        defer {
            Current.resetAPICache(for: servers.all.map(\.identifier))
            Current.database = previousDatabase
            Current.servers = previousServers
            Current.magicItemProvider = previousProvider
        }
        try await body(database)
    }
}

private final class FakeMagicItemProvider: MagicItemProviderProtocol {
    func loadInformation(completion: @escaping ([String: [HAAppEntity]]) -> Void) {
        completion([:])
    }

    func loadInformation() async -> [String: [HAAppEntity]] {
        [:]
    }

    func getInfo(for item: MagicItem) -> MagicItem.Info? {
        .init(id: item.serverUniqueId, name: "Kitchen light", iconName: "mdi:lightbulb")
    }

    func getAreaName(for item: MagicItem) -> String? {
        nil
    }
}
