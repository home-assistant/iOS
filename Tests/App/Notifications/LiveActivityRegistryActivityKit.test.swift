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

    /// Activities started outside the app's own start path are picked up from ActivityKit's stream;
    /// when one arrives for a tag already tracked, the one the server started last survives.
    @available(iOS 17.2, *)
    @Test func remoteStartsAreTrackedAndDuplicatesCollapse() async throws {
        let fixture = Fixture()
        let server = fixture.addServer(webhookID: "remote-starts")
        let registry = fixture.registry()
        let (starts, delivery) = AsyncStream.makeStream(of: Activity<HALiveActivityAttributes>.self)
        let observation = Task { await registry.observeRemoteActivityStarts(starts) }
        let tag = fixture.tag("remote")
        try await fixture.run {
            let first = try Fixture.request(tag: tag, startedAt: 100)
            delivery.yield(first)
            let tracked = await fixture.waitUntil(async: { await fixture.isTracking(first, in: registry) })
            #expect(tracked)
            // The same activity delivered again changes nothing.
            delivery.yield(first)

            let newer = try Fixture.request(tag: tag, startedAt: 200)
            delivery.yield(newer)
            let adopted = await fixture.waitUntil(async: { await fixture.isTracking(newer, in: registry) })
            #expect(adopted)
            let olderEnded = await fixture.waitUntil { Fixture.activities(tag).map(\.id) == [newer.id] }
            #expect(olderEnded)

            let stale = try Fixture.request(tag: tag, startedAt: 50)
            delivery.yield(stale)
            let staleEnded = await fixture.waitUntil { Fixture.activities(tag).map(\.id) == [newer.id] }
            #expect(staleEnded)
            await #expect(fixture.isTracking(newer, in: registry))

            // The survivor is observed: ending it elsewhere is reported.
            await newer.end(nil, dismissalPolicy: .immediate)
            let reported = await fixture.waitUntil {
                fixture.webhooks.sent.contains { $0.type == "live_activity_dismissed" && $0.tag == tag }
            }
            #expect(reported)
            #expect(fixture.webhooks.sent.contains { $0.server == server.identifier && $0.tag == tag })
        }
        delivery.finish()
        await observation.value
        // Release the token tags the tracking checks recorded.
        await registry.reattach()
        let released = await fixture.waitUntil { !LiveActivityRegistry.hasReportedToken(forTag: tag) }
        #expect(released)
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
                    passive: true,
                    server: origin.identifier,
                    type: "live_activity_token",
                    tag: tag,
                    pushToken: "feed"
                ),
            ])
            #expect(LiveActivityRegistry.hasReportedToken(forTag: tag))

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
            !LiveActivityRegistry.hasReportedToken(forTag: tag)
                && !LiveActivityRegistry.hasReportedToken(forTag: fixture.tag("token-orphan"))
        }
        #expect(released)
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

    /// Each push-to-start token the system issues is stored and sent to every server through a
    /// registration update.
    @available(iOS 17.2, *)
    @Test func pushToStartTokensAreStoredAndRegistered() async {
        let fixture = Fixture()
        fixture.addServer(webhookID: "push-to-start")
        let registry = fixture.registry()
        let (tokens, delivery) = AsyncStream.makeStream(of: Data.self)
        let observation = Task { await registry.observePushToStartTokens(tokens) }

        delivery.yield(Data([0xAB, 0x01]))
        delivery.finish()
        await observation.value

        #expect(fixture.storedPushToStartToken == "ab01")
        let registered = await fixture.waitUntil {
            fixture.webhooks.sent.contains { $0.type == "update_registration" }
        }
        #expect(registered)
    }
}
#endif
