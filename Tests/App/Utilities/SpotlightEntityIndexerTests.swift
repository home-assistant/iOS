import CoreSpotlight
import Foundation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The indexer's own passes, run against an index, defaults suite and notification center of the
/// test's own: a pass writes what the database holds and remembers it, an unchanged database is
/// skipped, entities and calendars that disappear are removed, and the app's lifecycle and the
/// database updater schedule, defer and resume passes.
///
/// `.sharedState`: the snapshot is read on a detached task from the global `Current.servers` and
/// `Current.database`, which are swapped for the duration of each test.
@Suite(.sharedState)
@MainActor
struct SpotlightEntityIndexerTests {
    private static let stateKey = "spotlightEntityIndexState"
    private static let eventStateKey = "spotlightIndexedCalendarEventIds"

    private struct IndexState: Decodable {
        let signature: String
        let entityIds: [String]
        let calendarIds: [String]?
    }

    @available(iOS 27.0, *)
    private struct Environment {
        let indexer: SpotlightEntityIndexer
        let defaults: UserDefaults
        let center: NotificationCenter
        let database: DatabaseQueue
        let servers: FakeServerManager
        let home: Server

        var state: IndexState? {
            defaults.data(forKey: SpotlightEntityIndexerTests.stateKey)
                .flatMap { try? JSONDecoder().decode(IndexState.self, from: $0) }
        }
    }

    private nonisolated static func entity(
        _ entityId: String,
        _ name: String,
        server: Server,
        icon: String? = nil,
        resolvedIcon: String? = nil,
        entityCategory: Int? = nil
    ) -> HAAppEntity {
        HAAppEntity(
            id: ServerEntity.uniqueId(serverId: server.identifier.rawValue, entityId: entityId),
            entityId: entityId,
            serverId: server.identifier.rawValue,
            domain: entityId.components(separatedBy: ".")[0],
            name: name,
            icon: icon,
            rawDeviceClass: nil,
            entityCategory: entityCategory,
            resolvedIcon: resolvedIcon
        )
    }

    /// Runs `body` with two loopback servers, a database holding a few of their entities and a
    /// calendar, and an indexer of the test's own.
    @available(iOS 27.0, *)
    private func withIndexer(_ body: (Environment) async throws -> Void) async throws {
        let previousServers = Current.servers
        let previousDatabase = Current.database
        let suiteName = "SpotlightEntityIndexerTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        let servers = FakeServerManager()
        let home = servers.add(identifier: "home", serverInfo: .loopback(name: "Home"))
        let cabin = servers.add(identifier: "cabin", serverInfo: .loopback(name: "Cabin"))
        let database = try SettingsTestDatabase.make()
        try await database.write { db in
            try Self.entity("light.kitchen", "Kitchen", server: home, icon: "mdi:ceiling-light").insert(db)
            try Self.entity("switch.fan", "Fan", server: home, resolvedIcon: "mdi:fan").insert(db)
            try Self.entity("sensor.unknown_kind", "Mystery", server: cabin).insert(db)
            try Self.entity("zzz.made_up", "Made up", server: cabin).insert(db)
            // Diagnostic entities stay out of the index.
            try Self.entity("sensor.signal", "Signal", server: cabin, entityCategory: 1).insert(db)
            try HACalendar(
                id: "home-calendar.family",
                serverId: home.identifier.rawValue,
                entityId: "calendar.family",
                name: "Family",
                backgroundColor: "#03a9f4",
                supportedFeatures: 0,
                sortOrder: 0
            ).insert(db)
        }
        Current.servers = servers
        Current.database = { database }
        let center = NotificationCenter()
        let indexer = SpotlightEntityIndexer(
            indexName: "SpotlightEntityIndexerTests-\(UUID().uuidString)",
            defaults: defaults,
            notificationCenter: center
        )
        defer {
            Current.servers = previousServers
            Current.database = previousDatabase
            defaults.removePersistentDomain(forName: suiteName)
        }

        try await body(Environment(
            indexer: indexer,
            defaults: defaults,
            center: center,
            database: database,
            servers: servers,
            home: home
        ))

        // Whatever pass the test scheduled has finished or is cancelled before the database goes.
        if let pending = indexer.reindexTask {
            pending.cancel()
            await pending.value
        }
    }

    /// A pass indexes every entity worth searching for and every calendar, and remembers them.
    @Test func aPassIndexesTheDatabaseAndRemembersIt() async throws {
        guard #available(iOS 27.0, *) else { return }
        try await withIndexer { environment in
            await environment.indexer.reindexEverything()

            let state = try #require(environment.state)
            let expected = [
                ("home", "light.kitchen"),
                ("home", "switch.fan"),
                ("cabin", "sensor.unknown_kind"),
                ("cabin", "zzz.made_up"),
            ].map { ServerEntity.uniqueId(serverId: $0.0, entityId: $0.1) }
            #expect(Set(state.entityIds) == Set(expected))
            #expect(state.calendarIds == ["home-calendar.family"])
            // Calendar events, of which there are none, are indexed alongside.
            #expect(environment.defaults.stringArray(forKey: Self.eventStateKey) == [])
        }
    }

    /// An unchanged database is not indexed again; a changed one replaces the stored state and
    /// drops what disappeared.
    @Test func onlyAChangedDatabaseIsIndexedAgain() async throws {
        guard #available(iOS 27.0, *) else { return }
        try await withIndexer { environment in
            await environment.indexer.reindexEverything()
            let first = try #require(environment.state)

            // Unchanged: the stored state stays exactly as it was.
            environment.defaults.set(["stale-event"], forKey: Self.eventStateKey)
            await environment.indexer.reindexEverything()
            try #expect(#require(environment.state).signature == first.signature)
            #expect(environment.defaults.stringArray(forKey: Self.eventStateKey) == ["stale-event"])

            // The fan and the calendar go away.
            try await environment.database.write { db in
                _ = try HAAppEntity.deleteOne(
                    db,
                    key: ServerEntity.uniqueId(serverId: environment.home.identifier.rawValue, entityId: "switch.fan")
                )
                _ = try HACalendar.deleteAll(db)
            }
            await environment.indexer.reindexEverything()

            let second = try #require(environment.state)
            #expect(second.signature != first.signature)
            #expect(second.entityIds.count == first.entityIds.count - 1)
            #expect(!second.entityIds.contains { $0.hasSuffix("switch.fan") })
            #expect(second.calendarIds == [])
            // The event that is no longer cached is dropped as well.
            #expect(environment.defaults.stringArray(forKey: Self.eventStateKey) == [])
        }
    }

    /// The database updater finishing schedules a pass, which runs after the coalescing delay.
    @Test func aDatabaseUpdateSchedulesAPass() async throws {
        guard #available(iOS 27.0, *) else { return }
        try await withIndexer { environment in
            environment.indexer.start()
            // Starting schedules the launch pass; replace it with the update's.
            environment.center.post(name: .appDatabaseUpdaterDidFinishRoutine, object: nil)

            // Generous: the system's index can take a while to answer a cold test host.
            await #expect(LoadTolerantDeadline.waitUntil(seconds: 120) { environment.indexer.reindexTask == nil })
            #expect(environment.state != nil)

            // Starting again installs nothing new.
            environment.indexer.start()
            #expect(environment.indexer.reindexTask == nil)
        }
    }

    /// Backgrounding cancels a pending pass and the next foreground redoes it; a foreground with
    /// nothing deferred leaves the pending pass alone.
    @Test func backgroundingDefersThePassToTheNextForeground() async throws {
        guard #available(iOS 27.0, *) else { return }
        try await withIndexer { environment in
            environment.indexer.start()
            let launchPass = try #require(environment.indexer.reindexTask)

            // Nothing was deferred yet: the launch pass stays scheduled. The background
            // notification's handler runs after the foreground one, so by the time the pass is
            // cancelled the foreground has been handled.
            environment.center.post(name: UIApplication.willEnterForegroundNotification, object: nil)
            #expect(environment.indexer.reindexTask == launchPass)
            environment.center.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
            await #expect(LoadTolerantDeadline.waitUntil { environment.indexer.reindexTask == nil })
            // Backgrounding again with nothing pending changes nothing.
            environment.center.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
            #expect(environment.state == nil)

            environment.center.post(name: UIApplication.willEnterForegroundNotification, object: nil)
            await #expect(LoadTolerantDeadline.waitUntil { environment.indexer.reindexTask != nil })
            #expect(environment.indexer.reindexTask != launchPass)
        }
    }

    /// Changes to the servers or to which servers Siri may use schedule a pass too.
    @Test func serverAndExposureChangesSchedulePasses() async throws {
        guard #available(iOS 27.0, *) else { return }
        try await withIndexer { environment in
            environment.indexer.start()
            environment.center.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
            await #expect(LoadTolerantDeadline.waitUntil { environment.indexer.reindexTask == nil })

            environment.servers.notify()
            await #expect(LoadTolerantDeadline.waitUntil { environment.indexer.reindexTask != nil })
            environment.center.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
            await #expect(LoadTolerantDeadline.waitUntil { environment.indexer.reindexTask == nil })

            environment.center.post(name: .siriEntityExposureDidChange, object: nil)
            await #expect(LoadTolerantDeadline.waitUntil { environment.indexer.reindexTask != nil })
        }
    }
}
