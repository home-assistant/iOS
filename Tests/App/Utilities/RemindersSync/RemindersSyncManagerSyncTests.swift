import EventKit
import Foundation
import GRDB
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// Whole sync passes through `syncAll()`, with Reminders access granted by an injected status and
/// the Reminders database replaced by `FakeRemindersEventStore`: the stored pairing is read, both
/// sides are fetched, the plan is applied to each, and the run is recorded in the history. Also
/// covers the access request and the lifecycle observers, through a notification center of the
/// test's own.
///
/// `.sharedState`: the manager reads `Current.servers`, `Current.database` and the cached API from
/// detached tasks, and the sync settings live in the app-group defaults; all are swapped globally.
@Suite(.sharedState)
@MainActor
struct RemindersSyncManagerSyncTests {
    private static let listId = "todo.shopping"
    private static let syncDate = Date(timeIntervalSince1970: 1_800_000_000)

    /// Counts how often the manager asked for the Reminders authorization status, which it does
    /// first thing in every sync attempt.
    private final class StatusProbe {
        var status: EKAuthorizationStatus
        var reads = 0

        init(_ status: EKAuthorizationStatus) {
            self.status = status
        }
    }

    private struct Environment {
        let server: Server
        let database: DatabaseQueue
        let connection: RemindersSyncAnsweringConnection
    }

    private nonisolated func config(
        id: String = "config",
        serverId: String,
        listId: String,
        direction: RemindersSyncDirection = .toReminders
    ) -> RemindersSyncConfig {
        RemindersSyncConfig(
            id: id,
            serverId: serverId,
            todoEntityId: Self.listId,
            todoEntityName: "Shopping",
            reminderListId: listId,
            reminderListName: "Groceries",
            direction: direction
        )
    }

    /// Runs `body` with one server whose API answers the state fetch with every todo feature, the
    /// item fetch with `items` (or `itemsFailure`), and everything else with an empty success; a
    /// fresh database; the default sync settings; and a fixed clock.
    private func withSyncEnvironment(
        items: [[String: Any]],
        itemsFailure: HAError? = nil,
        _ body: (Environment) async throws -> Void
    ) async throws {
        let previousServers = Current.servers
        let previousDatabase = Current.database
        let previousDate = Current.date
        let previousSettings = RemindersSyncSettings.current

        let servers = FakeServerManager()
        let server = servers.add(identifier: "server", serverInfo: .loopback())
        let database = try SettingsTestDatabase.make()
        let connection = RemindersSyncAnsweringConnection { request in
            let type = "\(request.type)"
            if type.contains("states/") {
                return .success(HAData(value: [
                    "entity_id": Self.listId,
                    "state": "2",
                    "attributes": ["supported_features": 127],
                ]))
            } else if type.contains("get_items") {
                if let itemsFailure {
                    return .failure(itemsFailure)
                }
                return .success(HAData(value: [
                    "changed_states": [Any](),
                    "service_response": [Self.listId: ["items": items]],
                ]))
            } else {
                return .success(.empty)
            }
        }
        let api = HomeAssistantAPI(server: server)
        api.connection = connection

        Current.servers = servers
        Current.database = { database }
        Current.date = { Self.syncDate }
        Current.setCachedApi(api, for: server.identifier)
        RemindersSyncSettings().save()
        defer {
            Current.resetAPICache(for: [server.identifier])
            Current.servers = previousServers
            Current.database = previousDatabase
            Current.date = previousDate
            previousSettings.save()
        }

        try await body(Environment(server: server, database: database, connection: connection))
    }

    private func history(_ database: DatabaseQueue) throws -> [RemindersSyncHistoryEntry] {
        try database.read { db in try RemindersSyncHistoryEntry.fetchAll(db) }
    }

    private func storedConfig(_ database: DatabaseQueue, id: String = "config") throws -> RemindersSyncConfig? {
        try database.read { db in try RemindersSyncConfig.fetchOne(db, key: id) }
    }

    /// Home Assistant → Reminders: a new item becomes a reminder, a renamed item renames its
    /// reminder, and a removed item removes its reminder. The writes are committed once, the
    /// pairing's links follow, the run is recorded and the pairing is stamped as synced.
    @Test func aSyncPassMirrorsHomeAssistantIntoReminders() async throws {
        let store = FakeRemindersEventStore()
        let list = store.addList("Groceries")
        let bread = store.addReminder("Bread old")
        let gone = store.addReminder("Gone")
        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: { .authorized })

        try await withSyncEnvironment(items: [
            ["summary": "Milk", "uid": "u-milk", "status": "needs_action"],
            ["summary": "Bread", "uid": "u-bread", "status": "needs_action"],
        ]) { environment in
            let config = config(serverId: environment.server.identifier.rawValue, listId: list.calendarIdentifier)
            try await environment.database.write { db in
                try config.insert(db)
                for (uid, reminder) in [("u-bread", bread), ("u-gone", gone)] {
                    try RemindersSyncItemLink(
                        configId: config.id,
                        todoItemUid: uid,
                        reminderId: reminder.calendarItemIdentifier,
                        lastKnownTitle: reminder.title,
                        lastKnownCompleted: false,
                        lastKnownNotes: nil,
                        lastKnownDue: nil
                    ).insert(db)
                }
            }

            await manager.syncAll()

            #expect(!manager.isSyncing)
            #expect(Set(store.saved) == ["Milk", "Bread"])
            #expect(store.removed == ["Gone"])
            #expect(store.commits == 1)
            #expect(bread.title == "Bread")

            let entries = try history(environment.database)
            #expect(entries.count == 1)
            let entry = try #require(entries.first)
            #expect(entry.success)
            #expect(entry.error == nil)
            #expect(entry.listLabel == "Groceries ↔ Shopping")
            #expect(entry.date == Self.syncDate)
            #expect(Set(entry.detailLines) == [
                L10n.RemindersSync.History.Detail.createdReminder("Milk"),
                L10n.RemindersSync.History.Detail.updatedReminder("Bread"),
                L10n.RemindersSync.History.Detail.deletedReminder("Gone"),
            ])

            let links = try await environment.database.read { db in try RemindersSyncItemLink.fetchAll(db) }
            #expect(Set(links.map(\.todoItemUid)) == ["u-milk", "u-bread"])
            try #expect(storedConfig(environment.database)?.lastSyncDate == Self.syncDate)

            // Nothing is written to Home Assistant in this direction.
            let types = environment.connection.requests.map { "\($0.type)" }
            #expect(types.count == 2)
            #expect(types.contains { $0.contains("states/\(Self.listId)") })
            #expect(types.contains { $0.contains("get_items") })
        }
    }

    /// A pass that changes nothing leaves no history entry, but still stamps the pairing.
    @Test func anUnchangedPassIsNotRecorded() async throws {
        let store = FakeRemindersEventStore()
        let list = store.addList("Groceries")
        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: { .authorized })

        try await withSyncEnvironment(items: []) { environment in
            let config = config(serverId: environment.server.identifier.rawValue, listId: list.calendarIdentifier)
            try await environment.database.write { db in try config.insert(db) }

            await manager.syncAll()

            try #expect(history(environment.database).isEmpty)
            #expect(store.commits == 0)
            try #expect(storedConfig(environment.database)?.lastSyncDate == Self.syncDate)
        }
    }

    /// A failed fetch is recorded as a failed run and leaves the pairing unstamped.
    @Test func aFailedFetchIsRecordedAsAFailedRun() async throws {
        let store = FakeRemindersEventStore()
        let list = store.addList("Groceries")
        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: { .authorized })

        try await withSyncEnvironment(
            items: [],
            itemsFailure: .internal(debugDescription: "list unavailable")
        ) { environment in
            let config = config(serverId: environment.server.identifier.rawValue, listId: list.calendarIdentifier)
            try await environment.database.write { db in try config.insert(db) }

            await manager.syncAll()

            let entry = try #require(history(environment.database).first)
            #expect(!entry.success)
            #expect(entry.error != nil)
            #expect(entry.detailLines.isEmpty)
            try #expect(storedConfig(environment.database)?.lastSyncDate == nil)
            #expect(store.saved.isEmpty)
        }
    }

    /// A pairing whose server or Reminders list is gone is skipped without touching either side.
    @Test func pairingsWithoutAServerOrListAreSkipped() async throws {
        let store = FakeRemindersEventStore()
        let list = store.addList("Groceries")
        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: { .authorized })

        try await withSyncEnvironment(items: []) { environment in
            try await environment.database.write { db in
                try config(id: "no-server", serverId: "removed-server", listId: list.calendarIdentifier).insert(db)
                try config(id: "no-list", serverId: environment.server.identifier.rawValue, listId: "deleted-list")
                    .insert(db)
            }

            await manager.syncAll()

            #expect(environment.connection.requests.isEmpty)
            try #expect(history(environment.database).isEmpty)
            try #expect(storedConfig(environment.database, id: "no-server")?.lastSyncDate == nil)
            try #expect(storedConfig(environment.database, id: "no-list")?.lastSyncDate == nil)
        }
    }

    /// With nothing configured there is nothing to fetch.
    @Test func withoutPairingsNothingIsFetched() async throws {
        let store = FakeRemindersEventStore()
        store.addList("Groceries")
        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: { .authorized })

        try await withSyncEnvironment(items: []) { environment in
            await manager.syncAll()

            #expect(!manager.isSyncing)
            #expect(environment.connection.requests.isEmpty)
        }
    }

    @Test func theSystemStatusMapsOntoTheManagersState() {
        var expectations: [(EKAuthorizationStatus, RemindersSyncManager.AuthorizationState)] = [
            (.notDetermined, .notDetermined),
            (.authorized, .authorized),
            (.denied, .denied),
            (.restricted, .denied),
        ]
        if #available(iOS 17.0, *) {
            expectations += [(.fullAccess, .authorized), (.writeOnly, .denied)]
        }
        for (status, state) in expectations {
            let manager = RemindersSyncManager(eventStore: FakeRemindersEventStore(), authorizationStatus: { status })
            #expect(manager.authorizationState == state)
        }
    }

    /// The access request reports the user's answer, and a failed request as a refusal.
    @Test(arguments: [true, false, nil] as [Bool?])
    func requestingAccessReportsTheAnswer(_ answer: Bool?) async {
        let store = FakeRemindersEventStore()
        store.accessAnswer = answer
        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: { .notDetermined })

        let granted = await manager.requestAccess()

        #expect(granted == (answer == true))
    }

    /// The Reminders lists come back sorted by title for the picker.
    @Test func reminderListsAreSortedByTitle() async {
        let store = FakeRemindersEventStore()
        store.addList("work")
        store.addList("Groceries")
        store.addList("Home")
        let manager = RemindersSyncManager(eventStore: store, authorizationStatus: { .authorized })

        let titles = await manager.reminderLists().map(\.title)

        #expect(titles == ["Groceries", "Home", "work"])
    }

    /// The foreground refresh keeps attempting syncs; backgrounding stops it and drops the pending
    /// sync, and returning to the foreground schedules a sync that runs a second later.
    @Test func lifecycleNotificationsStartAndStopSyncs() async throws {
        let previousSettings = RemindersSyncSettings.current
        defer { previousSettings.save() }
        // Background refresh stays off: submitting a request crashes a test host, where
        // `RemindersSyncBackgroundRefresher.register()` never ran.
        var settings = RemindersSyncSettings()
        settings.backgroundRefreshInterval = 0
        settings.foregroundRefreshInterval = 0.02
        settings.save()

        let probe = StatusProbe(.denied)
        let center = NotificationCenter()
        let manager = RemindersSyncManager(
            eventStore: FakeRemindersEventStore(),
            authorizationStatus: {
                probe.reads += 1
                return probe.status
            },
            notificationCenter: center
        )
        manager.start()

        // The periodic refresh attempts a sync on every tick.
        await #expect(LoadTolerantDeadline.waitUntil { probe.reads >= 2 })

        center.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
        await #expect(LoadTolerantDeadline.waitUntil { manager.pendingSyncTask == nil })

        settings.foregroundRefreshInterval = 0
        settings.save()
        let readsBeforeForeground = probe.reads
        center.post(name: UIApplication.willEnterForegroundNotification, object: nil)
        await #expect(LoadTolerantDeadline.waitUntil { manager.pendingSyncTask != nil })
        // The scheduled sync runs once its delay has passed.
        await #expect(LoadTolerantDeadline.waitUntil { probe.reads > readsBeforeForeground })

        await manager.stopForTesting()
        #expect(manager.pendingSyncTask == nil)
    }
}
