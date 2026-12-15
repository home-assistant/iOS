import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Drives the servers rows of the settings list: each row's context menu refreshes, makes default
/// and deletes its server, rows reorder, and each row shows the server's name and signed-in user.
///
/// `.sharedState`: the rows read `Current.servers`, the API cache and the database updater from the
/// main run loop, so they are swapped globally.
@Suite(.sharedState)
@MainActor
struct ServersListViewTests {
    /// Records refresh requests instead of updating the app database.
    private final class RecordingDatabaseUpdater: AppDatabaseUpdaterProtocol {
        private(set) var updated: [Identifier<Server>] = []

        func stop() {}

        func update(server: Server, forceUpdate: Bool, showProgress: Bool) {
            updated.append(server.identifier)
        }
    }

    /// Two servers on a closed loopback port whose APIs answer from mock connections, an updater that
    /// only records, and nobody listening for onboarding.
    private func withServers(
        _ body: (FakeServerManager, [HAMockConnection], RecordingDatabaseUpdater) async throws -> Void
    ) async throws {
        let previousServers = Current.servers
        let previousUpdater = Current.appDatabaseUpdater
        let previousObservation = Current.onboardingObservation
        let servers = FakeServerManager(initial: 0)
        let updater = RecordingDatabaseUpdater()
        var connections: [HAMockConnection] = []
        for (index, name) in ["Home", "Cabin"].enumerated() {
            var info = ServerInfo.fake()
            info.remoteName = name
            info.sortOrder = index
            info.connection.set(address: URL(string: "http://127.0.0.1:9/\(name)"), for: .external)
            let server = servers.add(identifier: .init(rawValue: "list-\(name)-\(UUID().uuidString)"), serverInfo: info)
            let api = HomeAssistantAPI(server: server)
            let connection = HAMockConnection()
            api.connection = connection
            Current.setCachedApi(api, for: server.identifier)
            connections.append(connection)
        }
        let identifiers = servers.all.map(\.identifier)
        Current.servers = servers
        Current.appDatabaseUpdater = updater
        Current.onboardingObservation = .init()
        defer {
            for connection in connections {
                connection.pendingRequests.removeAll()
                connection.pendingSubscriptions.removeAll()
            }
            Current.resetAPICache(for: identifiers)
            Current.servers = previousServers
            Current.appDatabaseUpdater = previousUpdater
            Current.onboardingObservation = previousObservation
        }
        try await body(servers, connections, updater)
    }

    private func show() async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(List { ServersListView() })
    }

    /// Refresh asks the updater for that server, Make default moves it first, and Delete removes it
    /// once confirmed.
    @Test func contextMenusRefreshReorderAndDelete() async throws {
        try await withServers { servers, _, updater in
            let driver = await show()
            defer { driver.close() }
            let cabin = try #require(servers.all.last)
            // Two servers, the automatic switching link and "Add".
            try #require(driver.rowCount(inSection: 0) == 4)

            try await #require(driver.chooseContextMenuItem(
                L10n.Settings.ConnectionSection.refreshServer,
                at: IndexPath(item: 1, section: 0)
            ))
            #expect(updater.updated == [cabin.identifier])

            try await #require(driver.chooseContextMenuItem(
                L10n.Settings.ConnectionSection.makeDefault,
                at: IndexPath(item: 1, section: 0)
            ))
            #expect(cabin.info.sortOrder == 0)

            try await #require(driver.chooseContextMenuItem(
                L10n.Settings.ConnectionSection.DeleteServer.title,
                at: IndexPath(item: 1, section: 0)
            ))
            await #expect(driver.waitUntil { driver.alert != nil })
            await driver.tapAlertButton(L10n.Settings.ConnectionSection.DeleteServer.title)
            await #expect(driver.waitUntil(timeout: 30) { servers.all.count == 1 })
        }
    }

    /// Dragging a server below another stores the new order.
    @Test func rowsReorderTheServers() async throws {
        try await withServers { servers, _, _ in
            let driver = await show()
            defer { driver.close() }
            let home = try #require(servers.all.first)

            await driver.moveRow(from: IndexPath(item: 0, section: 0), to: IndexPath(item: 1, section: 0))
            #expect(home.info.sortOrder == 1)
        }
    }

    /// Each row shows the name of the user signed in to its server, and follows a renamed server.
    @Test func rowsShowTheSignedInUserAndFollowRenames() async throws {
        try await withServers { servers, connections, _ in
            let driver = await show()
            defer { driver.close() }

            let deadline = Date().addingTimeInterval(30)
            var labels: [String] = []
            while Date() < deadline, !labels.contains(where: { $0.contains("Jane") }) {
                for connection in connections {
                    while !connection.pendingRequests.isEmpty {
                        let pending = connection.pendingRequests.removeFirst()
                        if pending.request.type == .currentUser {
                            pending.completion(.success(.dictionary([
                                "id": "user-1",
                                "name": "Jane",
                                "is_owner": false,
                                "is_admin": true,
                                "credentials": [],
                                "mfa_modules": [],
                            ])))
                        } else {
                            pending.completion(.failure(.internal(debugDescription: "unsupported")))
                        }
                    }
                }
                labels = await driver.accessibilityLabels()
            }
            #expect(labels.contains { $0.contains("Jane") })

            let home = try #require(servers.all.first)
            home.update { $0.remoteName = "Main house" }
            var renamed: [String] = []
            let renameDeadline = Date().addingTimeInterval(10)
            while Date() < renameDeadline, !renamed.contains(where: { $0.contains("Main house") }) {
                renamed = await driver.accessibilityLabels()
            }
            #expect(renamed.contains { $0.contains("Main house") })
        }
    }
}
