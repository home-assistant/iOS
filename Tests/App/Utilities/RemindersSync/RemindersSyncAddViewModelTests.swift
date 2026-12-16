import EventKit
import Foundation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The new-pairing form: it offers the servers that have to-do lists, the Reminders lists from the
/// manager's store, preselects the first of each, keeps or drops earlier picks on reload, and saves
/// only a complete pairing that doesn't exist yet.
///
/// `.sharedState`: the form reads `Current.servers` and `Current.database`, and saving writes the
/// app-group sync settings' background refresh; all are swapped globally.
@Suite(.sharedState)
@MainActor
struct RemindersSyncAddViewModelTests {
    private func todo(_ entityId: String, _ name: String, server: Server, domain: String = "todo") -> HAAppEntity {
        HAAppEntity(
            id: ServerEntity.uniqueId(serverId: server.identifier.rawValue, entityId: entityId),
            entityId: entityId,
            serverId: server.identifier.rawValue,
            domain: domain,
            name: name,
            icon: nil,
            rawDeviceClass: nil,
            entityCategory: nil,
            isHidden: nil
        )
    }

    /// Runs `body` with two servers holding to-do lists and a third holding only a light, in a
    /// fresh database seeded with `configs`, with background refresh off so saving never submits a
    /// background task request to the test host.
    private func withServers(
        configs: (_ home: Server, _ cabin: Server) -> [RemindersSyncConfig] = { _, _ in [] },
        _ body: (_ home: Server, _ cabin: Server, _ database: DatabaseQueue) async throws -> Void
    ) async throws {
        let previousServers = Current.servers
        let previousSettings = RemindersSyncSettings.current
        let servers = FakeServerManager()
        let home = servers.add(identifier: "home", serverInfo: .loopback(name: "Home"))
        let cabin = servers.add(identifier: "cabin", serverInfo: .loopback(name: "Cabin"))
        let empty = servers.add(identifier: "empty", serverInfo: .loopback(name: "Empty"))
        Current.servers = servers
        var settings = RemindersSyncSettings()
        settings.backgroundRefreshInterval = 0
        settings.save()
        defer {
            Current.servers = previousServers
            previousSettings.save()
        }

        try await SettingsTestDatabase.with({ db in
            for entity in [
                todo("todo.shopping", "Shopping", server: home),
                todo("todo.chores", "Chores", server: home),
                todo("todo.firewood", "Firewood", server: cabin),
            ] {
                try entity.insert(db)
            }
            try todo("light.porch", "Porch", server: empty, domain: "light").insert(db)
            for config in configs(home, cabin) {
                try config.insert(db)
            }
        }) { database in
            try await body(home, cabin, database)
        }
    }

    private func store() -> FakeRemindersEventStore {
        let store = FakeRemindersEventStore()
        store.addList("Groceries")
        store.addList("Errands")
        return store
    }

    @Test func loadingOffersServersWithListsAndPicksTheFirstOfEach() async throws {
        let store = store()
        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: { .authorized })
        try await withServers { home, cabin, _ in
            let viewModel = RemindersSyncAddViewModel(manager: manager)
            #expect(!viewModel.hasLoaded)
            #expect(!viewModel.canSave)

            await viewModel.load()

            #expect(viewModel.hasLoaded)
            #expect(viewModel.hasTodoLists)
            #expect(Set(viewModel.servers.map(\.identifier)) == [home.identifier, cabin.identifier])
            #expect(viewModel.reminderLists.map(\.title) == ["Errands", "Groceries"])
            #expect(viewModel.selectedReminderListId == viewModel.reminderLists.first?.calendarIdentifier)
            let selectedServer = try #require(viewModel.selectedServerId)
            #expect(selectedServer == viewModel.servers.first?.identifier.rawValue)
            #expect(viewModel.selectedTodoEntityId == viewModel.todoEntities.first?.entityId)
            #expect(viewModel.canSave)
            #expect(store.accessRequests == 0)
        }
    }

    /// Access that was never asked for is requested while loading.
    @Test func loadingAsksForAccessThatWasNeverRequested() async throws {
        let store = store()
        store.accessAnswer = false
        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: { .notDetermined })
        try await withServers { _, _, _ in
            let viewModel = RemindersSyncAddViewModel(manager: manager)

            await viewModel.load()

            #expect(store.accessRequests == 1)
            #expect(viewModel.reminderLists.count == 2)
        }
    }

    /// Picks that no longer exist after a reload are replaced by the first available ones; picks
    /// that still exist are kept.
    @Test func reloadingReplacesPicksThatNoLongerExist() async throws {
        let manager = RemindersSyncManager(eventStore: store(), authorizationStatus: { .authorized })
        try await withServers { home, _, _ in
            let viewModel = RemindersSyncAddViewModel(manager: manager)
            viewModel.selectedServerId = "removed-server"
            viewModel.selectedTodoEntityId = "todo.removed"
            viewModel.selectedReminderListId = "removed-list"

            await viewModel.load()

            #expect(viewModel.selectedServerId == viewModel.servers.first?.identifier.rawValue)
            #expect(viewModel.selectedTodoEntityId == viewModel.todoEntities.first?.entityId)
            #expect(viewModel.selectedReminderListId == viewModel.reminderLists.first?.calendarIdentifier)

            // Picks other than the defaults survive a reload.
            viewModel.selectedServerId = home.identifier.rawValue
            viewModel.selectedServerChanged()
            let secondList = try #require(viewModel.todoEntities.last?.entityId)
            #expect(secondList != viewModel.todoEntities.first?.entityId)
            viewModel.selectedTodoEntityId = secondList
            let groceries = try #require(viewModel.reminderLists.first { $0.title == "Groceries" }?.calendarIdentifier)
            viewModel.selectedReminderListId = groceries

            await viewModel.load()

            #expect(viewModel.selectedServerId == home.identifier.rawValue)
            #expect(viewModel.selectedTodoEntityId == secondList)
            #expect(viewModel.selectedReminderListId == groceries)
        }
    }

    /// Changing the server resets a to-do list pick that belongs to the previous one.
    @Test func changingTheServerResetsTheListPick() async throws {
        let manager = RemindersSyncManager(eventStore: store(), authorizationStatus: { .authorized })
        try await withServers { home, cabin, _ in
            let viewModel = RemindersSyncAddViewModel(manager: manager)
            await viewModel.load()

            viewModel.selectedServerId = cabin.identifier.rawValue
            viewModel.selectedServerChanged()
            #expect(viewModel.selectedTodoEntityId == "todo.firewood")

            // A pick that belongs to the server is kept.
            viewModel.selectedServerId = home.identifier.rawValue
            viewModel.selectedTodoEntityId = "todo.shopping"
            viewModel.selectedServerChanged()
            #expect(viewModel.selectedTodoEntityId == "todo.shopping")
        }
    }

    /// The exact pairing that already exists can't be saved again.
    @Test func anExistingPairingCannotBeSavedAgain() async throws {
        let store = store()
        let groceries = try #require(store.lists.first)
        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: { .authorized })
        try await withServers(configs: { home, _ in
            [RemindersSyncConfig(
                id: "existing",
                serverId: home.identifier.rawValue,
                todoEntityId: "todo.shopping",
                todoEntityName: "Shopping",
                reminderListId: groceries.calendarIdentifier,
                reminderListName: "Groceries",
                direction: .bothWays
            )]
        }) { home, _, database in
            let viewModel = RemindersSyncAddViewModel(manager: manager)
            await viewModel.load()
            viewModel.selectedServerId = home.identifier.rawValue
            viewModel.selectedTodoEntityId = "todo.shopping"
            viewModel.selectedReminderListId = groceries.calendarIdentifier

            #expect(viewModel.isDuplicate)
            #expect(!viewModel.canSave)
            #expect(!viewModel.save())
            let count = try await database.read { db in try RemindersSyncConfig.fetchCount(db) }
            #expect(count == 1)
        }
    }

    /// Saving stores the pairing with the names of both lists and starts its first sync.
    @Test func savingStoresThePairing() async throws {
        let store = store()
        let errands = try #require(store.lists.last)
        let probe = AuthorizationReads()
        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: {
            probe.count += 1
            return .denied
        })
        try await withServers { home, _, database in
            let viewModel = RemindersSyncAddViewModel(manager: manager)
            await viewModel.load()
            viewModel.selectedServerId = home.identifier.rawValue
            viewModel.selectedTodoEntityId = "todo.chores"
            viewModel.selectedReminderListId = errands.calendarIdentifier
            viewModel.direction = .toHomeAssistant
            let readsBeforeSave = probe.count

            #expect(viewModel.save())

            let saved = try await #require(database.read { db in try RemindersSyncConfig.fetchOne(db) })
            #expect(saved.serverId == home.identifier.rawValue)
            #expect(saved.todoEntityId == "todo.chores")
            #expect(saved.todoEntityName == "Chores")
            #expect(saved.reminderListId == errands.calendarIdentifier)
            #expect(saved.reminderListName == "Errands")
            #expect(saved.direction == .toHomeAssistant)
            // The first sync was started (it stops at the authorization check here).
            await #expect(LoadTolerantDeadline.waitUntil { probe.count > readsBeforeSave })
            await manager.stopForTesting()
        }
    }

    private final class AuthorizationReads {
        var count = 0
    }
}
