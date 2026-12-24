#if canImport(ActivityKit)
import ActivityKit
import Foundation
@testable import Shared
import SharedTesting
import Testing

/// The registry against real ActivityKit: the app host can present Live Activities on the simulator,
/// which the logic-test host cannot. Every activity a test starts carries a tag of its own and is
/// ended before the test returns.
///
/// `.isolatedEnvironment`: the servers, webhooks and notifications the registry reports to are fakes
/// (a closed loopback port and recorders), reached through the registry's own tasks, which inherit the
/// test's environment. `.serialized`: `reattach()` and the remote-start stream see every running activity.
@Suite(
    .isolatedEnvironment,
    .serialized,
    .enabled(if: ActivityAuthorizationInfo().areActivitiesEnabled)
)
struct LiveActivityRegistryActivityKitTests {
    @available(iOS 17.2, *)
    private typealias Fixture = LiveActivityRegistryFixture

    @available(iOS 17.2, *)
    @Test func startThenUpdateChangesTheRunningActivity() async throws {
        let fixture = Fixture()
        let tag = fixture.tag("update")
        let registry = fixture.registry()
        try await fixture.run {
            let started = try await registry.startOrUpdate(
                tag: tag,
                title: "Laundry",
                serverWebhookId: nil,
                state: .init(message: "Washing"),
                relevanceScore: nil,
                alert: false
            )
            #expect(started)
            let activity = try #require(Fixture.activities(tag).first)
            #expect(activity.attributes.title == "Laundry")
            #expect(activity.content.state.message == "Washing")

            let updated = try await registry.startOrUpdate(
                tag: tag,
                title: "Laundry",
                serverWebhookId: nil,
                state: .init(message: "Drying"),
                relevanceScore: 0.9,
                alert: true
            )
            #expect(updated)
            let applied = await fixture.waitUntil {
                Fixture.activities(tag).map(\.content.state.message) == ["Drying"]
            }
            #expect(applied)
            #expect(Fixture.activities(tag).first?.content.relevanceScore == 0.9)
        }
    }

    /// Ending a tracked activity stops observing it first, so the registry's own end is not reported
    /// back to the servers as a dismissal.
    @available(iOS 17.2, *)
    @Test func endingATrackedActivityDismissesItQuietly() async throws {
        let fixture = Fixture()
        fixture.addServer(webhookID: "end-quietly")
        let tag = fixture.tag("end")
        let registry = fixture.registry()
        try await fixture.run {
            try await registry.startOrUpdate(
                tag: tag,
                title: "Oven",
                serverWebhookId: nil,
                state: .init(message: "Preheating"),
                relevanceScore: nil,
                alert: false
            )
            #expect(Fixture.activities(tag).count == 1)

            await registry.end(tag: tag, dismissalPolicy: .immediate)

            let ended = await fixture.waitUntil { Fixture.activities(tag).isEmpty }
            #expect(ended)
            #expect(!fixture.webhooks.sent.contains { $0.type == "live_activity_dismissed" && $0.tag == tag })
        }
    }

    /// An activity ended outside the registry (by the user or the system) is reported to every server
    /// as dismissed and forgotten, so the next start for its tag requests a new activity.
    @available(iOS 17.2, *)
    @Test func anActivityEndedElsewhereIsReportedDismissed() async throws {
        let fixture = Fixture()
        let server = fixture.addServer(webhookID: "ended-elsewhere")
        let tag = fixture.tag("elsewhere")
        let registry = fixture.registry()
        try await fixture.run {
            try await registry.startOrUpdate(
                tag: tag,
                title: "Dryer",
                serverWebhookId: nil,
                state: .init(message: "Drying"),
                relevanceScore: nil,
                alert: false
            )
            let first = try #require(Fixture.activities(tag).first)

            await first.end(nil, dismissalPolicy: .immediate)

            let reported = await fixture.waitUntil {
                fixture.webhooks.sent.contains { $0.type == "live_activity_dismissed" && $0.tag == tag }
            }
            #expect(reported)
            #expect(fixture.webhooks.sent.filter { $0.type == "live_activity_dismissed" && $0.tag == tag } == [
                .init(
                    passive: false,
                    server: server.identifier,
                    type: "live_activity_dismissed",
                    tag: tag,
                    pushToken: nil
                ),
            ])

            let restarted = try await registry.startOrUpdate(
                tag: tag,
                title: "Dryer",
                serverWebhookId: nil,
                state: .init(message: "Drying again"),
                relevanceScore: nil,
                alert: false
            )
            #expect(restarted)
            let second = try #require(Fixture.activities(tag).first)
            #expect(second.id != first.id)
        }
    }

    /// A registry that lost track of a running activity (after a relaunch) updates it instead of
    /// starting a second one, and can still end one it never tracked.
    @available(iOS 17.2, *)
    @Test func aRegistryThatLostTrackAdoptsTheRunningActivity() async throws {
        let fixture = Fixture()
        let tag = fixture.tag("adopt")
        try await fixture.run {
            try await fixture.registry().startOrUpdate(
                tag: tag,
                title: "Washer",
                serverWebhookId: nil,
                state: .init(message: "Washing"),
                relevanceScore: nil,
                alert: false
            )
            let original = try #require(Fixture.activities(tag).first)

            let relaunched = fixture.registry()
            let updated = try await relaunched.startOrUpdate(
                tag: tag,
                title: "Washer",
                serverWebhookId: nil,
                state: .init(message: "Rinsing"),
                relevanceScore: nil,
                alert: true
            )
            #expect(updated)
            let adopted = await fixture.waitUntil {
                Fixture.activities(tag).map(\.content.state.message) == ["Rinsing"]
            }
            #expect(adopted)
            #expect(Fixture.activities(tag).map(\.id) == [original.id])

            await fixture.registry().end(tag: tag, dismissalPolicy: .immediate)
            let ended = await fixture.waitUntil { Fixture.activities(tag).isEmpty }
            #expect(ended)
        }
    }

    /// On relaunch, duplicates for one tag collapse to the activity the server started last, including
    /// when the registry was tracking the older one.
    @available(iOS 17.2, *)
    @Test func reattachKeepsTheNewestDuplicate() async throws {
        let fixture = Fixture()
        let tag = fixture.tag("reattach")
        let registry = fixture.registry()
        try await fixture.run {
            let older = try Fixture.request(tag: tag, startedAt: 100)
            // Adopts the only running activity for the tag, so the registry tracks the older one.
            try await registry.startOrUpdate(
                tag: tag,
                title: "Timer",
                serverWebhookId: nil,
                state: .init(message: "Older"),
                relevanceScore: nil,
                alert: false
            )
            let newer = try Fixture.request(tag: tag, startedAt: 200)
            #expect(Set(Fixture.activities(tag).map(\.id)) == [older.id, newer.id])

            await registry.reattach()

            let collapsed = await fixture.waitUntil { Fixture.activities(tag).map(\.id) == [newer.id] }
            #expect(collapsed)

            // The newer one is tracked now: ending the tag ends it.
            await registry.end(tag: tag, dismissalPolicy: .immediate)
            let ended = await fixture.waitUntil { Fixture.activities(tag).isEmpty }
            #expect(ended)
        }
    }

    /// A per-activity push token goes to the server that started the activity, is remembered so a
    /// relaunch can release it, and is never sent for an activity the registry does not track.
    @available(iOS 17.2, *)
    @Test func pushTokensAreReportedToTheOriginServer() async throws {
        let fixture = Fixture()
        let origin = fixture.addServer(webhookID: "token-origin")
        let other = fixture.addServer(webhookID: "token-other")
        let tag = fixture.tag("token")
        let registry = fixture.registry()
        try await fixture.run {
            try await registry.startOrUpdate(
                tag: tag,
                title: "Car",
                serverWebhookId: "token-origin",
                state: .init(message: "Charging"),
                relevanceScore: nil,
                alert: false
            )
            let activity = try #require(Fixture.activities(tag).first)

            await registry.reportPushToken("feed", for: activity)

            #expect(fixture.webhooks.sent.filter { $0.pushToken == "feed" } == [
                .init(
                    passive: false,
                    server: origin.identifier,
                    type: "live_activity_token",
                    tag: tag,
                    pushToken: "feed"
                ),
            ])
            #expect(fixture.hasReportedToken(forTag: tag))

            // An origin no current server matches (its server was removed) falls back to every server.
            let orphanTag = fixture.tag("token-orphan")
            try await registry.startOrUpdate(
                tag: orphanTag,
                title: "Car",
                serverWebhookId: "removed-server",
                state: .init(message: "Charging"),
                relevanceScore: nil,
                alert: false
            )
            let orphan = try #require(Fixture.activities(orphanTag).first)
            await registry.reportPushToken("abba", for: orphan)
            #expect(Set(fixture.webhooks.sent.filter { $0.pushToken == "abba" }.map(\.server)) == [
                origin.identifier, other.identifier,
            ])

            // An activity this registry does not track (a superseded duplicate) never reports.
            let untracked = try Fixture.request(tag: fixture.tag("token-untracked"), startedAt: 1)
            await registry.reportPushToken("beef", for: untracked)
            #expect(!fixture.webhooks.sent.contains { $0.pushToken == "beef" })
        }
        // The activity is gone, so a relaunch releases its token and forgets the tag.
        await registry.reattach()
        let released = await fixture.waitUntil {
            !fixture.hasReportedToken(forTag: tag)
                && !fixture.hasReportedToken(forTag: fixture.tag("token-orphan"))
        }
        #expect(released)
        #expect(fixture.webhooks.sent.contains { $0.type == "live_activity_dismissed" && $0.tag == tag })
        #expect(fixture.webhooks.sent.contains {
            $0.type == "live_activity_dismissed" && $0.tag == fixture.tag("token-orphan")
        })
    }

    /// A start ActivityKit refuses (here: content over its size limit) is thrown to the caller and
    /// releases the tag, so the next start for it goes ahead.
    @available(iOS 17.2, *)
    @Test func aStartActivityKitRefusesReleasesTheTag() async throws {
        let fixture = Fixture()
        let tag = fixture.tag("refused")
        let registry = fixture.registry()
        try await fixture.run {
            await #expect(throws: (any Error).self) {
                try await registry.startOrUpdate(
                    tag: tag,
                    title: "Oversized",
                    serverWebhookId: nil,
                    state: .init(message: String(repeating: "x", count: 8192)),
                    relevanceScore: nil,
                    alert: false
                )
            }
            #expect(Fixture.activities(tag).isEmpty)

            let started = try await registry.startOrUpdate(
                tag: tag,
                title: "Fits",
                serverWebhookId: nil,
                state: .init(message: "Small"),
                relevanceScore: nil,
                alert: false
            )
            #expect(started)
            #expect(Fixture.activities(tag).count == 1)
        }
    }

    /// When no target server has a usable URL the token cannot reach Core, so the user is told once
    /// per activity; with no servers at all nothing is sent or shown.
    @available(iOS 17.2, *)
    @Test func anUnreachableTokenReportWarnsOnce() async throws {
        let fixture = Fixture()
        fixture.addServer(webhookID: "token-unreachable", reachable: false)
        let tag = fixture.tag("unreachable")
        let registry = fixture.registry()
        try await fixture.run {
            try await registry.startOrUpdate(
                tag: tag,
                title: "Car",
                serverWebhookId: "token-unreachable",
                state: .init(message: "Charging"),
                relevanceScore: nil,
                alert: false
            )
            let activity = try #require(Fixture.activities(tag).first)

            await registry.reportPushToken("cafe", for: activity)
            await registry.reportPushToken("cafe", for: activity)

            #expect(fixture.notifications.sentIDs == [.liveActivityTokenUnreachable])
            #expect(!fixture.webhooks.sent.contains { $0.pushToken == "cafe" })

            fixture.servers.removeAll()
            await registry.reportPushToken("f00d", for: activity)
            #expect(fixture.notifications.sentIDs == [.liveActivityTokenUnreachable])
            #expect(!fixture.webhooks.sent.contains { $0.pushToken == "f00d" })
        }
    }

    /// A failed `send(identifier: .liveActivity, ...)` returns `false` and does not mark the tag
    /// reported, and ending an activity cancels any pending `.liveActivity` token uploads for its tag.
    @available(iOS 17.2, *)
    @Test func failedTokenReportDoesNotMarkReportedAndEndCancelsPendingUploads() async throws {
        let fixture = Fixture()
        fixture.addServer(webhookID: "token-fail")
        fixture.webhooks.sendError = URLError(.notConnectedToInternet)
        let tag = fixture.tag("fail")
        let registry = fixture.registry()
        try await fixture.run {
            try await registry.startOrUpdate(
                tag: tag,
                title: "Timer",
                serverWebhookId: "token-fail",
                state: .init(message: "Running"),
                relevanceScore: nil,
                alert: false
            )
            let activity = try #require(Fixture.activities(tag).first)

            let reported = await registry.reportPushToken("abcd", for: activity)
            #expect(!reported)
            #expect(!fixture.hasReportedToken(forTag: tag))

            await registry.end(tag: tag, dismissalPolicy: .immediate)
            #expect(fixture.webhooks.didCancel(identifier: .liveActivity, forTag: tag))
            #expect(!fixture.webhooks.didCancel(identifier: .liveActivity, forTag: "unrelated-tag"))
        }
    }

    /// Reattaching an activity that already has a push token reports it through adoption wiring
    /// without waiting for `pushTokenUpdates`, and retries on a subsequent `reattach()` if the
    /// server was unreachable on the first attempt.
    @available(iOS 17.2, *)
    @Test func reattachReportsExistingTokenAndRetriesAfterServerBecomesReachable() async throws {
        let fixture = Fixture()
        fixture.addServer(webhookID: "token-reattach", reachable: false)
        let tag = fixture.tag("reattach-token")
        let registry = fixture.registry(currentPushToken: { activity in
            activity.attributes.tag == tag ? Data([0xAB, 0xCD]) : nil
        })
        try await fixture.run {
            _ = try Fixture.request(tag: tag, startedAt: 100)

            // First reattach adopts the activity while the server is unreachable.
            await registry.reattach()
            let warned = await fixture.waitUntil {
                fixture.notifications.sentIDs.contains(.liveActivityTokenUnreachable)
            }
            #expect(warned)
            #expect(!fixture.hasReportedToken(forTag: tag))

            // Server becomes reachable; next reattach (e.g. foreground) retries the current token.
            fixture.servers.removeAll()
            let server = fixture.addServer(webhookID: "token-reattach", reachable: true)
            await registry.reattach()

            let retried = await fixture.waitUntil {
                fixture.hasReportedToken(forTag: tag)
            }
            #expect(retried)
            #expect(fixture.webhooks.sent.filter { $0.pushToken == "abcd" } == [
                .init(
                    passive: false,
                    server: server.identifier,
                    type: "live_activity_token",
                    tag: tag,
                    pushToken: "abcd"
                ),
            ])
        }
    }

    /// Adopting an activity that already has a push token reports it immediately even when
    /// `pushTokenUpdates` emits nothing, deduplicates an OS replay, and still reports rotations.
    @available(iOS 17.2, *)
    @Test func observePushTokensReportsInitialTokenAndDeduplicatesReplay() async throws {
        let fixture = Fixture()
        let server = fixture.addServer(webhookID: "token-initial")
        let tag = fixture.tag("initial")
        let registry = fixture.registry()
        try await fixture.run {
            try await registry.startOrUpdate(
                tag: tag,
                title: "Mower",
                serverWebhookId: "token-initial",
                state: .init(message: "Mowing"),
                relevanceScore: nil,
                alert: false
            )
            let activity = try #require(Fixture.activities(tag).first)

            let (updates, continuation) = AsyncStream.makeStream(of: Data.self)
            let observeTask = Task {
                await registry.observePushTokens(
                    initialToken: Data([0xDE, 0xAD]),
                    updates: updates,
                    for: activity
                )
            }

            let initialSent = await fixture.waitUntil {
                fixture.webhooks.sent.contains { $0.tag == tag && $0.pushToken == "dead" }
            }
            #expect(initialSent)

            // Empty data and duplicate replay of initial token are ignored; rotation is reported.
            continuation.yield(Data())
            continuation.yield(Data([0xDE, 0xAD]))
            continuation.yield(Data([0xBE, 0xEF]))
            continuation.finish()
            await observeTask.value

            #expect(fixture.webhooks.sent.filter {
                $0.tag == tag && ["", "dead", "beef"].contains($0.pushToken ?? "")
            } == [
                .init(
                    passive: false,
                    server: server.identifier,
                    type: "live_activity_token",
                    tag: tag,
                    pushToken: "dead"
                ),
                .init(
                    passive: false,
                    server: server.identifier,
                    type: "live_activity_token",
                    tag: tag,
                    pushToken: "beef"
                ),
            ])
        }
    }

    /// A cancelled token report must not mark the tag as reported, and a stream error is caught
    /// cleanly without crashing observation.
    @available(iOS 17.2, *)
    @Test func cancelledTokenReportDoesNotMarkReportedAndStreamErrorsAreHandled() async throws {
        let fixture = Fixture()
        fixture.addServer(webhookID: "token-cancel")
        fixture.webhooks.sendError = CancellationError()
        let tag = fixture.tag("cancel")
        let registry = fixture.registry()
        try await fixture.run {
            try await registry.startOrUpdate(
                tag: tag,
                title: "Washer",
                serverWebhookId: "token-cancel",
                state: .init(message: "Spinning"),
                relevanceScore: nil,
                alert: false
            )
            let activity = try #require(Fixture.activities(tag).first)

            // Cancellation error from send must not mark the tag reported.
            let cancelledByWebhook = await registry.reportPushToken("1234", for: activity)
            #expect(!cancelledByWebhook)
            #expect(!fixture.hasReportedToken(forTag: tag))

            // A cancelled task skips sending altogether and does not record the tag.
            var releaseGate: AsyncStream<Void>.Continuation?
            let gate = AsyncStream<Void> { releaseGate = $0 }
            let cancelledTask = Task {
                for await _ in gate {}
                return await registry.reportPushToken("5678", for: activity)
            }
            cancelledTask.cancel()
            releaseGate?.finish()
            let reported = await cancelledTask.value
            #expect(!reported)
            #expect(fixture.webhooks.sent.filter { $0.pushToken == "5678" }.isEmpty)
            #expect(!fixture.hasReportedToken(forTag: tag))

            // Stream throwing a non-cancellation error is caught cleanly after reporting initial token.
            fixture.webhooks.sendError = nil
            let failingUpdates = AsyncThrowingStream<Data, Error> { continuation in
                continuation.finish(throwing: URLError(.networkConnectionLost))
            }
            await registry.observePushTokens(
                initialToken: Data([0xFA, 0xCE]),
                updates: failingUpdates,
                for: activity
            )
            #expect(fixture.webhooks.sent.contains { $0.pushToken == "face" && !$0.passive })
        }
    }
}
#endif
