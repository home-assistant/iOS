#if canImport(ActivityKit)
import ActivityKit
import Foundation
import PromiseKit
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

    /// A failed `sendLiveActivityToken` returns `false` and does not mark the tag reported, and
    /// ending an activity advances and cancels pending token uploads for its tag only.
    @available(iOS 17.2, *)
    @Test func failedTokenReportDoesNotMarkReportedAndEndCancelsPendingUploads() async throws {
        let fixture = Fixture()
        fixture.addServer(webhookID: "token-fail")
        fixture.webhooks.sendError = URLError(.notConnectedToInternet)
        let tag = fixture.tag("fail")
        let otherTag = fixture.tag("other-keep")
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
            try await registry.startOrUpdate(
                tag: otherTag,
                title: "Oven",
                serverWebhookId: "token-fail",
                state: .init(message: "Baking"),
                relevanceScore: nil,
                alert: false
            )
            let activity = try #require(Fixture.activities(tag).first)

            let reported = await registry.reportPushToken("abcd", for: activity)
            #expect(!reported)
            #expect(!fixture.hasReportedToken(forTag: tag))

            await registry.end(tag: tag, dismissalPolicy: .immediate)
            #expect(fixture.webhooks.cancelledLiveActivityUploads.contains { $0.tag == tag })
            #expect(!fixture.webhooks.cancelledLiveActivityUploads.contains { $0.tag == otherTag })
            #expect(Fixture.activities(otherTag).count == 1)
        }
    }

    /// Reattaching an activity that already has a push token reports it through adoption wiring
    /// without waiting for `pushTokenUpdates`, retries after server recovery, and also retries a
    /// rotated token whose first delivery failed even though an older token had succeeded.
    @available(iOS 17.2, *)
    @Test func reattachReportsExistingTokenAndRetriesFailedInitialAndRotatedTokens() async throws {
        let fixture = Fixture()
        fixture.addServer(webhookID: "token-reattach", reachable: false)
        let tag = fixture.tag("reattach-token")
        let tokenBox = TokenBox(Data([0xAB, 0xCD]))
        let registry = fixture.registry(currentPushToken: { activity in
            activity.attributes.tag == tag ? tokenBox.value : nil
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

            // Server becomes reachable; next reattach retries the current token.
            fixture.servers.removeAll()
            let server = fixture.addServer(webhookID: "token-reattach", reachable: true)
            await registry.reattach()

            let firstReported = await fixture.waitUntil {
                fixture.hasReportedToken(forTag: tag)
                    && fixture.webhooks.sent.contains { $0.pushToken == "abcd" && $0.server == server.identifier }
            }
            #expect(firstReported)

            // Token rotates to a new value; hold the first report pending (as if awaiting a background
            // fallback) and verify a subsequent `reattach()` replaces it immediately (`forceRetry`).
            tokenBox.value = Data([0xEF, 0x01])
            let (pendingPromise, pendingSeal) = Promise<Void>.pending()
            defer { pendingSeal.reject(WebhookError.replaced) }
            fixture.webhooks.sendHandler = { _, _, _, _ in pendingPromise }
            await registry.reattach()
            let pendingEntered = await fixture.waitUntil {
                fixture.webhooks.sent.contains { $0.pushToken == "ef01" && $0.server == server.identifier }
            }
            #expect(pendingEntered)

            fixture.webhooks.sendHandler = nil
            await registry.reattach()
            pendingSeal.reject(WebhookError.replaced)

            let rotatedReported = await fixture.waitUntil {
                fixture.webhooks.sent.filter {
                    $0.pushToken == "ef01" && $0.server == server.identifier
                }.count == 2
            }
            #expect(rotatedReported)
            #expect(fixture.webhooks.cancelledLiveActivityUploads.contains { $0.tag == tag })

            // Re-registering the same Server with a new webhookID invalidates its earlier
            // acknowledgement so `reattach()` reports the token to the new registration.
            server.info.connection.webhookID = "token-reattach-reregistered"
            await registry.reattach()
            let reregisteredReported = await fixture.waitUntil {
                fixture.webhooks.sent.filter {
                    $0.pushToken == "ef01" && $0.server == server.identifier
                }.count == 3
            }
            #expect(reregisteredReported)
        }
    }

    /// For an unknown-origin activity targeting multiple servers, `reattach()` retries only the
    /// servers that have not yet acknowledged `(activity.id, tokenHex)` without re-sending to servers
    /// that already succeeded.
    @available(iOS 17.2, *)
    @Test func reattachRetriesOnlyUnacknowledgedServersForUnknownOriginActivity() async throws {
        let fixture = Fixture()
        let serverA = fixture.addServer(webhookID: "multi-a")
        let serverB = fixture.addServer(webhookID: "multi-b")
        let tag = fixture.tag("reattach-multi")
        let registry = fixture.registry(currentPushToken: { activity in
            activity.attributes.tag == tag ? Data([0xCA, 0xFE]) : nil
        })
        try await fixture.run {
            _ = try Fixture.request(tag: tag, startedAt: 100)

            // Server A succeeds while Server B fails on initial attach.
            fixture.webhooks.sendHandler = { server, _, _, _ in
                if server.identifier == serverB.identifier {
                    return Promise(error: URLError(.notConnectedToInternet))
                }
                return .value(())
            }
            await registry.reattach()
            let partialRecorded = await fixture.waitUntil {
                fixture.hasReportedToken(forTag: tag)
                    && fixture.webhooks.sent.contains { $0.server == serverB.identifier && $0.pushToken == "cafe" }
            }
            #expect(partialRecorded)
            let serverASentCount = {
                fixture.webhooks.sent.filter { $0.server == serverA.identifier && $0.pushToken == "cafe" }.count
            }
            #expect(serverASentCount() == 1)

            // Server B recovers; next reattach sends only to Server B and skips Server A.
            fixture.webhooks.sendHandler = nil
            await registry.reattach()
            let recovered = await fixture.waitUntil {
                fixture.webhooks.sent.filter { $0.server == serverB.identifier && $0.pushToken == "cafe" }.count == 2
            }
            #expect(recovered)
            #expect(serverASentCount() == 1)
        }
    }

    /// Subscribes to `pushTokenUpdates` before sampling `currentToken`, reports the snapshot when no
    /// stream token has arrived, deduplicates an OS replay, and still reports subsequent rotations.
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
                    currentToken: { Data([0xDE, 0xAD]) },
                    makeUpdates: { updates },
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

    /// Mid-flight supersession cancels the older upload and prevents stale bookkeeping; a denied
    /// background assertion skips the report; and stream errors are caught cleanly.
    @available(iOS 17.2, *)
    @Test func midFlightSupersessionAndDeniedAssertionPreventStaleTokenDelivery() async throws {
        let fixture = Fixture()
        let server = fixture.addServer(webhookID: "token-cancel")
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

            // Hold the first upload mid-flight, then end the activity so the older upload is cancelled
            // and never marks the tag reported even if its underlying promise later resolves.
            let (firstPromise, firstSeal) = Promise<Void>.pending()
            fixture.webhooks.sendHandler = { _, _, _, _ in firstPromise }

            let inFlight = Task {
                await registry.reportPushToken("1234", for: activity)
            }
            defer {
                inFlight.cancel()
                firstSeal.reject(WebhookError.replaced)
            }
            let firstEntered = await fixture.waitUntil {
                fixture.webhooks.sent.contains { $0.pushToken == "1234" }
            }
            #expect(firstEntered)
            await registry.end(tag: tag, dismissalPolicy: .immediate)
            firstSeal.fulfill(())
            let firstResult = await inFlight.value
            #expect(!firstResult)
            #expect(!fixture.hasReportedToken(forTag: tag))
            #expect(fixture.webhooks.cancelledLiveActivityUploads.contains { $0.tag == tag })

            // Restart activity and test caller Task cancellation propagates to worker & webhook cancel.
            fixture.webhooks.sendHandler = nil
            try await registry.startOrUpdate(
                tag: tag,
                title: "Washer",
                serverWebhookId: "token-cancel",
                state: .init(message: "Rinsing"),
                relevanceScore: nil,
                alert: false
            )
            let restarted = try #require(Fixture.activities(tag).first)

            let (cancelPromise, cancelSeal) = Promise<Void>.pending()
            fixture.webhooks.sendHandler = { _, _, _, _ in cancelPromise }
            let cancellableCaller = Task {
                await registry.reportPushToken("9999", for: restarted)
            }
            defer {
                cancellableCaller.cancel()
                cancelSeal.reject(WebhookError.replaced)
            }
            let cancelEntered = await fixture.waitUntil {
                fixture.webhooks.sent.contains { $0.pushToken == "9999" }
            }
            #expect(cancelEntered)
            let cancellationsBefore = fixture.webhooks.cancelledLiveActivityUploads.count
            cancellableCaller.cancel()
            cancelSeal.fulfill(())
            let cancelledResult = await cancellableCaller.value
            #expect(!cancelledResult)
            #expect(!fixture.hasReportedToken(forTag: tag))
            #expect(fixture.webhooks.cancelledLiveActivityUploads.count > cancellationsBefore)

            // Denied background assertion starts zero unprotected connectivity/network work.
            fixture.webhooks.sendHandler = nil
            let previousRunner = Current.backgroundTask
            let previousRefresh = Current.connectivity.refreshNetworkInformation
            var refreshCalled = false
            defer {
                Current.backgroundTask = previousRunner
                Current.connectivity.refreshNetworkInformation = previousRefresh
            }
            Current.connectivity.refreshNetworkInformation = { refreshCalled = true }
            Current.backgroundTask = DenyingBackgroundTaskRunner()
            let denied = await registry.reportPushToken("5678", for: restarted)
            #expect(!denied)
            #expect(!refreshCalled)
            #expect(fixture.webhooks.sent.filter { $0.pushToken == "5678" }.isEmpty)
            Current.backgroundTask = previousRunner
            Current.connectivity.refreshNetworkInformation = previousRefresh

            // Stream throwing a non-cancellation error is caught cleanly after reporting initial token.
            let failingUpdates = AsyncThrowingStream<Data, Error> { continuation in
                continuation.finish(throwing: URLError(.networkConnectionLost))
            }
            await registry.observePushTokens(
                currentToken: { Data([0xFA, 0xCE]) },
                makeUpdates: { failingUpdates },
                for: restarted
            )
            #expect(fixture.webhooks.sent.contains {
                $0.pushToken == "face" && $0.server == server.identifier && !$0.passive
            })
        }
    }

    private final class TokenBox: @unchecked Sendable {
        private let lock = NSLock()
        private var storage: Data

        init(_ initial: Data) {
            self.storage = initial
        }

        var value: Data {
            get {
                lock.lock()
                defer { lock.unlock() }
                return storage
            }
            set {
                lock.lock()
                defer { lock.unlock() }
                storage = newValue
            }
        }
    }

    private final class DenyingBackgroundTaskRunner: HomeAssistantBackgroundTaskRunner {
        func callAsFunction<PromiseValue>(
            withName name: String,
            requiringAssertion: Bool,
            wrapping: (TimeInterval?) -> Promise<PromiseValue>
        ) -> Promise<PromiseValue> {
            requiringAssertion ? Promise(error: BackgroundTaskError.denied) : wrapping(nil)
        }
    }
}
#endif
