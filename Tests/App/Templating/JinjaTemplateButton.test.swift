import Foundation
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The row opens the editor sheet, and re-evaluates its template when the template changes. `.sharedState`: the
/// renderer looks its API up from a timer on the main run loop, which
/// reads the global `Current`.
@MainActor
@Suite(.sharedState)
struct JinjaTemplateButtonTests {
    /// Lets the test change the row's template the way the screens hosting it do.
    private struct Host: View {
        let servers: [Server]
        @State private var text = "{{ 1 }}"

        var body: some View {
            VStack {
                JinjaTemplateButton(
                    server: servers[0],
                    title: "Minimum",
                    text: $text,
                    showsTitle: true
                )
                Button("New template") { text = "{{ 2 }}" }
            }
        }
    }

    private func templates(_ connection: HAMockConnection) -> [String] {
        connection.pendingSubscriptions.compactMap { $0.request.data["template"] as? String }
    }

    @Test func theRowOpensTheEditorAndFollowsItsTemplate() async throws {
        let previousServers = Current.servers
        let previousApis = Current.cachedApis
        let servers = FakeServerManager()
        var connections: [HAMockConnection] = []
        var serverList: [Server] = []
        for index in 0 ..< 1 {
            var info = ServerInfo.fake()
            info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
            let server = servers.add(identifier: .init(rawValue: "jinja-button-\(index)"), serverInfo: info)
            let api = HomeAssistantAPI(server: server)
            let connection = HAMockConnection()
            api.connection = connection
            Current.cachedApis[server.identifier] = api
            connections.append(connection)
            serverList.append(server)
        }
        Current.servers = servers
        defer {
            for connection in connections {
                connection.pendingRequests.removeAll()
                connection.pendingSubscriptions.removeAll()
            }
            Current.cachedApis = previousApis
            Current.servers = previousServers
        }

        let driver = await SwiftUIScreenDriver.show(
            Host(servers: serverList),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }
        await #expect(driver.waitUntil { templates(connections[0]) == ["{{ 1 }}"] })

        await #expect(driver.tapButton(titled: "New template"))
        await #expect(driver.waitUntil { templates(connections[0]).last == "{{ 2 }}" })

        await #expect(driver.tapButton(titled: "Minimum"))
        await #expect(driver.waitUntil { driver.presented != nil })
        await driver.dismissPresented()
    }
}
