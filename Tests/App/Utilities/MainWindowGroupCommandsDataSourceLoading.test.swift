@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// The Entities menu cache, where the menu is shown: it loads on creation and again after every
/// database refresh.
///
/// `.sharedState`: the cache loads on a detached task, which reads the process-wide `Current`.
@Suite(.sharedState)
@MainActor
struct MainWindowGroupCommandsDataSourceLoadingTests {
    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    @Test func theMenuLoadsOnCreationAndAfterEachDatabaseRefresh() async throws {
        let database = try SettingsTestDatabase.make()
        Current.database = { database }
        let servers = FakeServerManager.loopback(1)
        Current.servers = servers
        let center = NotificationCenter()

        let sut = MainWindowGroupCommands.DataSource(notificationCenter: center, showsEntitiesMenu: true)

        let loaded = await waitUntil { sut.servers.count == 1 }
        #expect(loaded)
        #expect(sut.servers.first?.id == servers.all[0].identifier.rawValue)
        #expect(sut.servers.first?.floors.isEmpty == true)

        servers.addLoopback()
        center.post(name: .appDatabaseUpdaterDidFinishRoutine, object: nil)

        let reloaded = await waitUntil { sut.servers.count == 2 }
        #expect(reloaded)
    }
}
