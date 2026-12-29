import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

@MainActor
@Suite(.sharedState)
struct ServerDeletionSiriCleanupTests {
    @Test func deletingAServerDropsItsWatchSettings() async throws {
        let manager = FakeServerManager(initial: 0)
        let server = manager.addFake()
        server.update { $0.connection.set(address: nil, for: .external) }
        Current.servers = manager
        let serverId = server.identifier.rawValue
        try WatchServerSettings(serverId: serverId, isShown: false).save()
        #expect(WatchServerSettings.hiddenServerIds().contains(serverId))

        await server.deleteFromApp()

        #expect(!WatchServerSettings.hiddenServerIds().contains(serverId))
    }

    @Test func deletingAServerDropsItsSiriExposureRows() async throws {
        let previous = Current.servers
        defer { Current.servers = previous }
        let manager = FakeServerManager(initial: 0)
        let server = manager.addFake()
        server.update { $0.connection.set(address: nil, for: .external) }
        Current.servers = manager
        let serverId = server.identifier.rawValue
        try await SiriTestSeeding.clear(serverIds: [serverId])
        SiriServerExposure.setExposed(false, serverId: serverId)
        SiriEntityExposure.setExposed(false, serverId: serverId, entityId: "todo.a", domain: Domain.todo.rawValue)

        await server.deleteFromApp()

        let (serverRows, entityRows) = try await Current.database().read { db in
            try (
                SiriServerExposure.filter(key: serverId).fetchCount(db),
                SiriEntityExposure
                    .filter(Column(DatabaseTables.SiriEntityExposure.serverId.rawValue) == serverId)
                    .fetchCount(db)
            )
        }
        #expect(manager.all.isEmpty)
        #expect(serverRows == 0)
        #expect(entityRows == 0)
    }
}
