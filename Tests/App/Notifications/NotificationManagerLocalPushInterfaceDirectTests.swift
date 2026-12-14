import HAKit
import HAKit_Mocks
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing

/// The local push interface the simulator and Mac Catalyst use: a local push manager per server,
/// living in the app itself, whose state changes reach the observers registered for that server and
/// whose pushes are handed to the notification manager.
///
/// `.sharedState`: the tests swap `Current.servers`, the cached APIs and the notification history
/// store, which the managers read from main-queue callbacks.
@Suite(.sharedState)
@MainActor
struct NotificationManagerLocalPushInterfaceDirectTests {
    private final class RecordingCommandHandler: NotificationCommandHandler {
        var payloads: [[String: Any]] = []

        func handle(_ payload: [String: Any]) -> Promise<Void> {
            payloads.append(payload)
            return .value(())
        }
    }

    private final class StatusRecorder {
        var statuses: [NotificationManagerLocalPushStatus] = []

        var states: [LocalPushManager.State] {
            statuses.compactMap { status in
                if case let .allowed(state) = status { return state }
                return nil
            }
        }
    }

    private struct World {
        let servers: FakeServerManager
        let server: Server
        let connection: HAMockConnection
    }

    private func withWorld(_ body: (World) async throws -> Void) async throws {
        let previousServers = Current.servers
        let previousCachedApis = Current.cachedApis
        let previousHistory = Current.notificationHistoryStore
        let historyURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("local-push-direct-\(UUID().uuidString).json")
        defer {
            Current.servers = previousServers
            Current.cachedApis = previousCachedApis
            Current.notificationHistoryStore = previousHistory
            try? FileManager.default.removeItem(at: historyURL)
        }

        let servers = FakeServerManager()
        let server = IdleWebViewController.loopbackServer()
        servers.all.append(server)
        Current.servers = servers
        Current.notificationHistoryStore = NotificationHistoryStore(fileURL: historyURL)
        let connection = HAMockConnection()
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)

        try await body(World(servers: servers, server: server, connection: connection))
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition() {
            if Date() > deadline { return false }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        return true
    }

    @Test func stateChangesReachTheServersObservers() async throws {
        try await withWorld { world in
            let manager = NotificationManager()
            let interface = NotificationManagerLocalPushInterfaceDirect(delegate: manager)
            let recorder = StatusRecorder()
            let token = interface.addObserver(for: world.server) { recorder.statuses.append($0) }

            guard case .allowed(.establishing) = interface.status(for: world.server) else {
                Issue.record("expected the new manager to be establishing its channel")
                return
            }
            await #expect(waitUntil { !world.connection.pendingSubscriptions.isEmpty })
            let subscription = try #require(world.connection.pendingSubscriptions.first)

            subscription.initiated(.failure(.internal(debugDescription: "refused")))
            await #expect(waitUntil { recorder.states == [.unavailable] })

            subscription.initiated(.success(.empty))
            await #expect(waitUntil { recorder.states == [.unavailable, .available(received: 0)] })

            // Retrying is the extension's business; the direct interface has nothing to do.
            interface.retryLocalPush(for: world.server, reason: .appOpen)
            interface.scheduleAppOpenLocalPushRetries()

            token.cancel()
            subscription.initiated(.failure(.internal(debugDescription: "dropped")))
            guard case .allowed(.unavailable) = interface.status(for: world.server) else {
                Issue.record("expected the manager to report the dropped channel")
                return
            }
            #expect(recorder.states == [.unavailable, .available(received: 0)])
        }
    }

    @Test func pushesAreHandedToTheNotificationManager() async throws {
        try await withWorld { world in
            let manager = NotificationManager()
            let handler = RecordingCommandHandler()
            manager.commandManager.register(command: "update_widgets", handler: handler)
            let interface = NotificationManagerLocalPushInterfaceDirect(delegate: manager)

            _ = interface.status(for: world.server)
            await #expect(waitUntil { !world.connection.pendingSubscriptions.isEmpty })
            let subscription = try #require(world.connection.pendingSubscriptions.first)

            subscription.handler(HAMockCancellable({}), .dictionary(["message": "update_widgets"]))

            await #expect(waitUntil { handler.payloads.count == 1 })
            #expect(handler.payloads.first?["command"] as? String == "update_widgets")
        }
    }

    @Test func aRemovedServerLosesItsManager() async throws {
        try await withWorld { world in
            let manager = NotificationManager()
            let interface = NotificationManagerLocalPushInterfaceDirect(delegate: manager)

            _ = interface.status(for: world.server)
            await #expect(waitUntil { world.connection.pendingSubscriptions.count == 1 })
            let first = try #require(world.connection.pendingSubscriptions.first)

            world.servers.remove(identifier: world.server.identifier)
            world.servers.notify()
            await #expect(waitUntil { first.cancellable.wasCancelled })
        }
    }
}
