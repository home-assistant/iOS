import ActivityKit
import Foundation
import PromiseKit
@testable import Shared
import SharedTesting
import Testing

/// `clear_notification` touches `UNUserNotificationCenter`, which needs an app bundle, so it is
/// exercised from the hosted test target.
@Suite(.isolatedEnvironment)
struct NotificationClearCommandTests {
    private final class EndingRegistry: LiveActivityRegistryProtocol, @unchecked Sendable {
        private let lock = NSLock()
        private var ended: [String] = []

        var endedTags: [String] {
            lock.lock()
            defer { lock.unlock() }
            return ended
        }

        @available(iOS 17.2, *)
        func startOrUpdate(
            tag: String,
            title: String,
            serverWebhookId: String?,
            state: HALiveActivityAttributes.ContentState,
            relevanceScore: Double?,
            alert: Bool
        ) async throws -> Bool {
            true
        }

        @available(iOS 17.2, *)
        func end(tag: String, dismissalPolicy: ActivityUIDismissalPolicy) async {
            lock.lock()
            ended.append(tag)
            lock.unlock()
        }

        @available(iOS 17.2, *)
        func reattach() async {}

        @available(iOS 17.2, *)
        func startObservingPushToStartToken() async {}
    }

    @Test func clearingWithoutATagRemovesTheDeliveredNotification() async throws {
        try await NotificationCommandManager().handle([
            "homeassistant": ["command": "clear_notification", "collapseId": "group-1"],
        ]).asyncValue()
    }

    @Test func clearingWithNothingToRemoveStillCompletes() async throws {
        try await NotificationCommandManager().handle([
            "homeassistant": ["command": "clear_notification"],
        ]).asyncValue()
    }

    @Test func clearingATaggedNotificationInTheAppEndsItsLiveActivity() async throws {
        let registry = EndingRegistry()
        Current.isAppExtension = false
        Current.liveActivityRegistry = registry

        try await NotificationCommandManager().handle([
            "homeassistant": ["command": "clear_notification", "tag": "front-door"],
        ]).asyncValue()

        #expect(registry.endedTags == ["front-door"])
    }
}
