import Foundation
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// The server's notifications under the native tab bar, where the tabs show the web frontend: the
/// app's own screen lists the ones the bell counts, and dismisses them.
///
/// `.sharedState`: what the screen does reaches the server from its own tasks, which see the shared
/// `Current` the mocked server is installed in.
@Suite(.sharedState)
@MainActor
struct NativeTabBarNotificationsTests {
    @Test func theScreenListsTheNotificationsTheBellCountsAndDismissesThem() async throws {
        let previousServers = Current.servers
        let previousCachedApis = Current.cachedApis
        defer {
            Current.servers = previousServers
            Current.cachedApis = previousCachedApis
        }
        let servers = FakeServerManager()
        let server = servers.add(identifier: .init(rawValue: UUID().uuidString), serverInfo: .fake())
        Current.servers = servers
        let connection = HAMockConnection()
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        let suiteName = "NativeTabBarNotificationsTests"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let sidebar = MacSidebarViewModel(
            server: server,
            overlayState: WebFrontendOverlayState(),
            snapshotStore: MacSidebarSnapshotStore(userDefaults: defaults)
        )
        let model = NativeTabBarNotificationsModel(sidebar: sidebar)
        #expect(model.notifications.isEmpty)
        sidebar.start()
        defer {
            sidebar.stop()
            // The requests are never answered; left pending they would keep the connection alive.
            connection.pendingRequests.removeAll()
            connection.pendingSubscriptions.removeAll()
        }

        let subscription = try #require(connection.pendingSubscriptions.first {
            $0.request.type.command == "persistent_notification/subscribe"
        })
        subscription.handler(subscription.cancellable, .dictionary([
            "type": "current",
            "notifications": [
                "a": [
                    "notification_id": "a",
                    "title": "Login attempt failed",
                    "message": "From **192.168.0.20**",
                    "created_at": "2026-12-17T08:00:00+00:00",
                ],
                "b": [
                    "notification_id": "b",
                    "title": "HomeKit Pairing",
                    "message": "Enter the following code:\n### 052-29-848",
                    "created_at": "2026-12-17T09:00:00+00:00",
                ],
            ],
        ]))
        try #require(model.notifications.map(\.id) == ["b", "a"])
        #expect(sidebar.fixedItems.first { $0.kind == .notifications }?.badge == 2)

        let driver = await SwiftUIScreenDriver.show(
            NativeHomeNotificationsView(viewModel: model),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains("HomeKit Pairing"))
        #expect(labels.contains("052-29-848"))
        #expect(driver.rows.count == 2)

        await #expect(driver.swipeToDelete(IndexPath(item: 0, section: 0)))
        let dismissed = await driver.waitUntil { !calls(on: connection, service: "dismiss").isEmpty }
        #expect(dismissed)
        #expect(calls(on: connection, service: "dismiss").first?["notification_id"] as? String == "b")
        await answerCalls(on: connection)

        await #expect(driver.tapButton(titled: FrontendStrings.uiNotificationDrawerDismissAll))
        let dismissedAll = await driver.waitUntil { !calls(on: connection, service: "dismiss_all").isEmpty }
        #expect(dismissedAll)
        await answerCalls(on: connection)
    }

    /// Answers the actions sent so far, so that nothing still waits for the server once the test is over.
    private func answerCalls(on connection: HAMockConnection) async {
        let sent = connection.pendingRequests.filter { $0.request.type.command == "call_service" }
        connection.pendingRequests.removeAll { $0.request.type.command == "call_service" }
        for request in sent {
            request.completion(.success(.empty))
        }
        // What waited for the answers ends on the turns after them.
        for _ in sent {
            await Task.yield()
        }
    }

    /// The service data of the notification actions sent so far named `service`.
    private func calls(on connection: HAMockConnection, service: String) -> [[String: Any]] {
        connection.pendingRequests.map(\.request)
            .filter { $0.type.command == "call_service" }
            .filter {
                $0.data["domain"] as? String == "persistent_notification" && $0.data["service"] as? String == service
            }
            .map { $0.data["service_data"] as? [String: Any] ?? [:] }
    }
}
