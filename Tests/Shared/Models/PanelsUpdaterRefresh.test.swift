import Foundation
import GRDB
import HAKit
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// `PanelsUpdater.update()` end to end against a connection that answers on the spot. The updater
/// resolves its requests on PromiseKit's main-queue callbacks, which read the global `Current`, so the
/// suite swaps the global environment and serializes with every other shared-state test.
@Suite(.sharedState)
struct PanelsUpdaterRefreshTests {
    private final class Fixture {
        let server: Server
        let database: DatabaseQueue
        let connection: RespondingHAConnection

        private let previousServers = Current.servers
        private let previousDatabase = Current.database
        private let previousCachedApis = Current.cachedApis
        private let previousIsAppExtension = Current.isAppExtension

        init(respond: @escaping RespondingHAConnection.Responder) throws {
            // Without a host app the test process does not have the app's bundle identifier, which
            // reads as an app extension, and extensions skip the update.
            Current.isAppExtension = false

            var info = ServerInfo.fake()
            info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
            self.server = Server.fake(initial: info)
            let servers = FakeServerManager()
            servers.add(identifier: server.identifier, serverInfo: info)
            Current.servers = servers

            database = try DatabaseQueue()
            try AppPanelTable().createIfNeeded(database: database)
            let database = database
            Current.database = { database }

            self.connection = RespondingHAConnection(respond: respond)
            let api = HomeAssistantAPI(server: servers.all[0])
            api.connection = connection
            Current.cachedApis[server.identifier] = api
        }

        func restore() {
            Current.servers = previousServers
            Current.database = previousDatabase
            Current.cachedApis = previousCachedApis
            Current.isAppExtension = previousIsAppExtension
        }

        var storedPaths: [String] {
            let serverId = server.identifier.rawValue
            return (try? database.read { db in
                try AppPanel
                    .filter(Column(DatabaseTables.AppPanel.serverId.rawValue) == serverId)
                    .fetchAll(db)
                    .map(\.path)
                    .sorted()
            }) ?? []
        }
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition() {
            guard Date() < deadline else { return false }
            try? await Task.sleep(for: .milliseconds(10))
        }
        return true
    }

    @Test func refreshStoresEachServersPanels() async throws {
        let fixture = try Fixture { request in
            guard request.type == .webSocket("get_panels") else { return .success(.empty) }
            return .success(.dictionary([
                "lovelace": [
                    "component_name": "lovelace",
                    "url_path": "lovelace",
                    "title": "Overview",
                    "icon": NSNull(),
                    "show_in_sidebar": true,
                ],
                "map": [
                    "component_name": "map",
                    "url_path": "map",
                    "title": "Map",
                    "icon": "mdi:map",
                    "show_in_sidebar": true,
                ],
            ]))
        }
        defer { fixture.restore() }

        // Held for the whole wait: the answer reaches the updater through a weak reference.
        let updater = PanelsUpdater()
        updater.update()

        let stored = await waitUntil { fixture.storedPaths == ["lovelace", "map"] }
        #expect(stored)
        withExtendedLifetime(updater) {}
        #expect(fixture.connection.sentCommands.first == "get_panels")
    }

    /// A refresh still waiting for its answer is cancelled when the app goes to the background.
    @Test func backgroundingCancelsAPendingRefresh() async throws {
        let fixture = try Fixture { _ in nil }
        defer { fixture.restore() }
        let updater = PanelsUpdater()

        updater.update()
        #expect(fixture.connection.sentCommands == ["get_panels"])
        await MainActor.run {
            NotificationCenter.default.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
        }

        #expect(fixture.connection.cancellations == 1)
        // Leave every other listener in the process foregrounded again.
        await MainActor.run {
            NotificationCenter.default.post(name: UIApplication.didBecomeActiveNotification, object: nil)
        }
    }
}
