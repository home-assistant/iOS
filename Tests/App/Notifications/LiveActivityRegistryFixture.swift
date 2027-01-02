#if canImport(ActivityKit)
import ActivityKit
import Foundation
@testable import Shared

/// Fakes for driving `LiveActivityRegistry` against real ActivityKit: servers on a closed loopback
/// port, a webhook recorder, a local-notification recorder and an in-memory push-to-start token store,
/// all installed in the calling test's (isolated) `Current`.
@available(iOS 17.2, *)
final class LiveActivityRegistryFixture: @unchecked Sendable {
    let servers = FakeServerManager()
    let webhooks = LiveActivityRecordingWebhooks()
    let notifications = LiveActivityRecordingNotificationDispatcher()
    private let tagPrefix = "registry-test-\(UUID().uuidString.prefix(8))"
    private let defaultsSuiteName = "live-activity-fixture-\(UUID().uuidString)"
    let reportedTokenDefaults: UserDefaults?
    private(set) var storedPushToStartToken: String?

    init() {
        self.reportedTokenDefaults = UserDefaults(suiteName: defaultsSuiteName)
        reportedTokenDefaults?.removePersistentDomain(forName: defaultsSuiteName)
        Current.servers = servers
        Current.webhooks = webhooks
        Current.notificationDispatcher = notifications
    }

    deinit {
        reportedTokenDefaults?.removePersistentDomain(forName: defaultsSuiteName)
    }

    /// Adds a server whose webhook resolves to a closed loopback port, or to nothing when `reachable` is false.
    @discardableResult
    func addServer(webhookID: String, reachable: Bool = true) -> Server {
        var info = ServerInfo.fake()
        info.connection.set(address: reachable ? URL(string: "http://127.0.0.1:9") : nil, for: .external)
        info.connection.webhookID = webhookID
        return servers.add(identifier: .init(rawValue: webhookID), serverInfo: info)
    }

    func tag(_ name: String) -> String {
        "\(tagPrefix)-\(name)"
    }

    func registry(
        currentPushToken: @escaping @Sendable (Activity<HALiveActivityAttributes>) -> Data? = { $0.pushToken }
    ) -> LiveActivityRegistry {
        LiveActivityRegistry(
            pushToStartTokenStore: .init(
                read: { [weak self] in self?.storedPushToStartToken },
                write: { [weak self] in self?.storedPushToStartToken = $0 }
            ),
            reportedTokenDefaults: reportedTokenDefaults,
            currentPushToken: currentPushToken
        )
    }

    func hasReportedToken(forTag tag: String) -> Bool {
        reportedTokenDefaults?.stringArray(forKey: LiveActivityRegistry.reportedTokenTagsKey)?.contains(tag) == true
    }

    /// Running activities carrying `tag`.
    static func activities(_ tag: String) -> [Activity<HALiveActivityAttributes>] {
        Activity<HALiveActivityAttributes>.activities.filter { $0.attributes.tag == tag }
    }

    /// Requests an activity directly from ActivityKit, as a push-to-start or an earlier launch would have.
    @discardableResult
    static func request(tag: String, startedAt: TimeInterval) throws -> Activity<HALiveActivityAttributes> {
        try Activity<HALiveActivityAttributes>.request(
            attributes: .init(tag: tag, title: "Started elsewhere", serverWebhookId: nil, startedAt: startedAt),
            content: .init(state: .init(message: "Started at \(startedAt)"), staleDate: nil),
            pushType: nil
        )
    }

    /// Whether `registry` currently tracks `activity`: only the tracked activity for a tag reports its
    /// push token. Needs a reachable server.
    func isTracking(_ activity: Activity<HALiveActivityAttributes>, in registry: LiveActivityRegistry) async -> Bool {
        let token = UUID().uuidString
        await registry.reportPushToken(token, for: activity)
        return webhooks.sent.contains { $0.pushToken == token }
    }

    /// Runs `body`, then ends every activity this fixture's tags started, whether or not `body` threw.
    func run(_ body: () async throws -> Void) async throws {
        do {
            try await body()
        } catch {
            await endAll()
            throw error
        }
        await endAll()
    }

    private func endAll() async {
        for activity in Activity<HALiveActivityAttributes>.activities
            where activity.attributes.tag.hasPrefix(tagPrefix) {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    /// Waits up to 30 s for `condition`, returning whether it held.
    func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition() {
            guard Date() < deadline else { return false }
            try? await Task.sleep(nanoseconds: 20_000_000)
        }
        return true
    }

    /// Waits up to 30 s for the asynchronous `condition`, returning whether it held.
    func waitUntil(async condition: () async -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while await !condition() {
            guard Date() < deadline else { return false }
            try? await Task.sleep(nanoseconds: 20_000_000)
        }
        return true
    }
}
#endif
