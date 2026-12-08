import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// The new-pairing sheet, loaded from a stand-in Reminders store and a seeded database before it is
/// rendered: the form with a server picker and the duplicate warning, and the empty state shown
/// when no server has a to-do list.
///
/// `.sharedState`: loading reads `Current.servers` and `Current.database`, which are swapped
/// globally.
@Suite(.sharedState)
@MainActor
struct RemindersSyncAddViewTests {
    private func server(_ id: String, _ name: String, in servers: FakeServerManager) -> Server {
        servers.add(identifier: .init(rawValue: id), serverInfo: .loopback(name: name))
    }

    private func todo(_ entityId: String, _ name: String, server: Server) -> HAAppEntity {
        HAAppEntity(
            id: ServerEntity.uniqueId(serverId: server.identifier.rawValue, entityId: entityId),
            entityId: entityId,
            serverId: server.identifier.rawValue,
            domain: "todo",
            name: name,
            icon: nil,
            rawDeviceClass: nil,
            entityCategory: nil,
            isHidden: nil
        )
    }

    /// Loads a view model against `seed`, with the servers `makeServers` adds, and returns it.
    private func loadedViewModel(
        store: FakeRemindersEventStore,
        makeServers: (FakeServerManager) -> [Server],
        seed: @escaping ([Server], Database) throws -> Void
    ) async throws -> RemindersSyncAddViewModel {
        let previousServers = Current.servers
        let servers = FakeServerManager()
        let added = makeServers(servers)
        Current.servers = servers
        defer { Current.servers = previousServers }

        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: { .authorized })
        let viewModel = RemindersSyncAddViewModel(manager: manager)
        try await SettingsTestDatabase.with({ db in try seed(added, db) }) { _ in
            await viewModel.load()
        }
        return viewModel
    }

    @Test func testFormWithDuplicateWarning() async throws {
        let store = FakeRemindersEventStore()
        let groceries = store.addList("Groceries")
        store.addList("Errands")
        let viewModel = try await loadedViewModel(store: store) { servers in
            [server("home", "Home", in: servers), server("cabin", "Cabin", in: servers)]
        } seed: { servers, db in
            try todo("todo.shopping", "Shopping", server: servers[0]).insert(db)
            try todo("todo.firewood", "Firewood", server: servers[1]).insert(db)
            try RemindersSyncConfig(
                id: "existing",
                serverId: "home",
                todoEntityId: "todo.shopping",
                todoEntityName: "Shopping",
                reminderListId: groceries.calendarIdentifier,
                reminderListName: "Groceries",
                direction: .bothWays
            ).insert(db)
        }
        viewModel.selectedServerId = "home"
        viewModel.selectedTodoEntityId = "todo.shopping"
        viewModel.selectedReminderListId = groceries.calendarIdentifier
        viewModel.direction = .toReminders
        #expect(viewModel.isDuplicate)

        assertLightDarkSnapshots(
            of: RemindersSyncAddView(viewModel: viewModel),
            layout: .fixed(width: 390, height: 900)
        )
    }

    @Test func testNoTodoLists() async throws {
        let store = FakeRemindersEventStore()
        store.addList("Groceries")
        let viewModel = try await loadedViewModel(store: store) { servers in
            [server("home", "Home", in: servers)]
        } seed: { _, _ in }
        #expect(viewModel.hasLoaded)
        #expect(!viewModel.hasTodoLists)

        assertLightDarkSnapshots(
            of: RemindersSyncAddView(viewModel: viewModel),
            layout: .fixed(width: 390, height: 600)
        )
    }

    /// On screen, picking another server swaps the list for one of that server's, and Save stores
    /// the pairing. Background refresh stays off so saving submits nothing to the test host.
    @Test func savingFromTheSheetStoresThePairing() async throws {
        let previousServers = Current.servers
        let previousSettings = RemindersSyncSettings.current
        let servers = FakeServerManager()
        let home = server("home", "Home", in: servers)
        let cabin = server("cabin", "Cabin", in: servers)
        Current.servers = servers
        var settings = RemindersSyncSettings()
        settings.backgroundRefreshInterval = 0
        settings.save()
        defer {
            Current.servers = previousServers
            previousSettings.save()
        }
        let store = FakeRemindersEventStore()
        store.addList("Groceries")
        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: { .denied })
        let viewModel = RemindersSyncAddViewModel(manager: manager)

        try await SettingsTestDatabase.with({ db in
            try todo("todo.shopping", "Shopping", server: home).insert(db)
            try todo("todo.firewood", "Firewood", server: cabin).insert(db)
        }) { database in
            let driver = await SwiftUIScreenDriver.show(
                RemindersSyncAddView(viewModel: viewModel),
                inNavigationStack: false
            )
            defer { driver.close() }
            await #expect(driver.waitUntil { viewModel.hasLoaded })
            let other = try #require(viewModel.servers.first { $0.identifier.rawValue != viewModel.selectedServerId })
            let otherList = other.identifier == home.identifier ? "todo.shopping" : "todo.firewood"

            viewModel.selectedServerId = other.identifier.rawValue
            await #expect(driver.waitUntil { viewModel.selectedTodoEntityId == otherList })
            await #expect(driver.tapButton(titled: L10n.saveLabel))

            let saved = try await database.read { db in try RemindersSyncConfig.fetchAll(db) }
            #expect(saved.map(\.todoEntityId) == [otherList])
            #expect(saved.map(\.serverId) == [other.identifier.rawValue])
            await manager.stopForTesting()
        }
    }
}
