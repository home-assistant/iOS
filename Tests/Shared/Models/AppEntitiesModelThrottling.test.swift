import Foundation
import GRDB
import HAKit
@testable import Shared
import SharedTesting
import Testing

/// When `AppEntitiesModel` writes: once at first, again within the quiet period only when the number
/// of entities changed, and never into a database it cannot read.
@Suite(.sharedState)
struct AppEntitiesModelThrottlingTests {
    private final class Events: @unchecked Sendable {
        private let lock = NSLock()
        private var texts: [String] = []

        func add(_ event: ClientEvent) {
            lock.lock()
            texts.append(event.text)
            lock.unlock()
        }

        var all: [String] {
            lock.lock()
            defer { lock.unlock() }
            return texts
        }
    }

    private func entity(_ entityId: String) throws -> HAEntity {
        try HAEntity(
            entityId: entityId,
            state: "on",
            lastChanged: Date(),
            lastUpdated: Date(),
            attributes: [:],
            context: .init(id: "context", userId: nil, parentId: nil)
        )
    }

    private func storedIDs(in database: DatabaseQueue, serverId: String) throws -> [String] {
        try database.read { db in
            try HAAppEntity
                .filter(Column(DatabaseTables.AppEntity.serverId.rawValue) == serverId)
                .fetchAll(db)
        }.map(\.entityId).sorted()
    }

    @Test func aChangedCountIsWrittenWithinTheQuietPeriodAndAnUnchangedOneIsNot() async throws {
        let database = try DatabaseQueue(path: ":memory:")
        try HAppEntityTable().createIfNeeded(database: database)
        try DisplayEntityRegistryTable().createIfNeeded(database: database)
        Current.database = { database }
        Current.clientEventStore = MockClientEventStore(onAddEvent: { _ in })
        let serverId = "throttling-\(UUID().uuidString)"
        let server = Server.fake(identifier: .init(rawValue: serverId))
        let model = AppEntitiesModel()

        try await model.updateModel([entity("light.a")], server: server)
        try #expect(storedIDs(in: database, serverId: serverId) == ["light.a"])

        // Same count right after: skipped, so the renamed entity is not stored.
        try await model.updateModel([entity("light.b")], server: server)
        try #expect(storedIDs(in: database, serverId: serverId) == ["light.a"])

        // A different count goes through even inside the quiet period.
        try await model.updateModel([entity("light.b"), entity("light.c")], server: server)
        try #expect(storedIDs(in: database, serverId: serverId) == ["light.b", "light.c"])
    }

    @Test func aDatabaseThatCannotBeReadIsReported() async throws {
        let events = Events()
        let empty = try DatabaseQueue(path: ":memory:")
        Current.database = { empty }
        Current.clientEventStore = MockClientEventStore(onAddEvent: events.add)
        let server = Server.fake(identifier: .init(rawValue: "unreadable-\(UUID().uuidString)"))

        try await AppEntitiesModel().updateModel([entity("light.a")], server: server)

        #expect(events.all.count == 1)
        #expect(events.all.first?.hasPrefix("Update database App Entities FAILED") == true)
    }
}
