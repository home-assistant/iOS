#if os(iOS) && !targetEnvironment(macCatalyst)
import ActivityKit
import CryptoKit
import Foundation
import HAKit
import PromiseKit

/// Stale date offset for all Live Activity content updates.
/// Activities are marked stale after 30 minutes if no further updates arrive.
private let kLiveActivityStaleInterval: TimeInterval = 30 * 60
private let kLiveActivityDefaultRelevanceScore: Double = 0.5

public protocol LiveActivityRegistryProtocol: AnyObject {
    @available(iOS 17.2, macOS 14.2, *)
    @discardableResult
    func startOrUpdate(
        tag: String,
        title: String,
        serverWebhookId: String?,
        state: HALiveActivityAttributes.ContentState,
        relevanceScore: Double?,
        alert: Bool
    ) async throws -> Bool
    @available(iOS 17.2, macOS 14.2, *)
    func end(tag: String, dismissalPolicy: ActivityUIDismissalPolicy) async
    @available(iOS 17.2, macOS 14.2, *)
    func reattach() async
    @available(iOS 17.2, macOS 14.2, *)
    func startObservingPushToStartToken() async
    @available(iOS 17.2, macOS 14.2, *)
    func startObservingRemoteActivityStarts() async
}

public extension LiveActivityRegistryProtocol {
    @available(iOS 17.2, macOS 14.2, *)
    func startObservingRemoteActivityStarts() async {}
}

/// Thread-safe registry for active `Activity<HALiveActivityAttributes>` instances.
///
/// Uses Swift's actor isolation to protect the `[String: Entry]` dictionary from
/// concurrent access by push handler queues, token observer tasks, and the main app.
///
/// The reservation pattern prevents TOCTOU races where two pushes with the same `tag`
/// arrive back-to-back before the first `Activity.request(...)` completes.
@available(iOS 17.2, macOS 14.2, *)
public actor LiveActivityRegistry: LiveActivityRegistryProtocol {
    // MARK: - Types

    struct Entry {
        let activity: Activity<HALiveActivityAttributes>
        let observationTask: Task<Void, Never>
        var tokenReportTask: Task<Void, Never>?
        var tokenReportGeneration: UInt64 = 0
        var inFlightTokenHex: String?
        var hasReceivedStreamToken = false
    }

    struct Update {
        let state: HALiveActivityAttributes.ContentState
        let relevanceScore: Double?

        func inheriting(_ previous: Update?) -> Update {
            guard relevanceScore == nil, let inherited = previous?.relevanceScore else { return self }
            return Update(state: state, relevanceScore: inherited)
        }

        func content(
            after previous: ActivityContent<HALiveActivityAttributes.ContentState>?
        ) -> ActivityContent<HALiveActivityAttributes.ContentState> {
            ActivityContent(
                state: state,
                staleDate: LiveActivityRegistry.staleDate(for: state),
                relevanceScore: relevanceScore ?? previous?.relevanceScore ?? kLiveActivityDefaultRelevanceScore
            )
        }
    }

    // MARK: - Webhook Constants (wire-format frozen — tested in LiveActivityContractTests)

    /// Webhook type for reporting a new per-activity push token to HA.
    static let webhookTypeToken = "live_activity_token"
    /// Keys in the token webhook request data dictionary.
    static let tokenWebhookKeys: Set<String> = ["tag", "push_token", "expires_at"]
    /// ActivityKit limits Dynamic Island updates to 12 hours and Live Activities may persist longer; push tokens
    /// are given a 12-hour TTL to match the Dynamic Island cap.
    static let pushTokenTimeToLive: TimeInterval = 12 * 60 * 60

    /// Webhook type for reporting that a Live Activity was dismissed.
    static let webhookTypeDismissed = "live_activity_dismissed"
    /// Keys in the dismissed webhook request data dictionary.
    static let dismissedWebhookKeys: Set<String> = ["tag"]

    // MARK: - State

    /// Tags currently in-flight (reserved but not yet confirmed or cancelled).
    private var reserved: Set<String> = []

    /// Tags where `end()` arrived while still reserved — activity must be dismissed on confirm.
    private var cancelledReservations: Set<String> = []

    /// Latest state received for a tag while it was still reserved (in-flight start).
    /// Applied to the activity immediately after `confirmReservation` completes.
    private var pendingState: [String: Update] = [:]

    /// Confirmed, running Live Activities keyed by tag.
    private var entries: [String: Entry] = [:]

    /// Tags we already warned the user about being unable to report a push token for. Keeps a
    /// retried token report (ActivityKit re-issues tokens) from re-alerting for the same activity.
    private var unreachableWarnedTags: Set<String> = []

    /// Persistent home of the push-to-start token; Keychain in the app, in-memory in tests.
    private let pushToStartTokenStore: LiveActivityPushToStartTokenStore

    /// Persistent store for tags Core currently holds a per-activity token for.
    private let reportedTokenDefaults: UserDefaults?

    /// Reads an activity's current push token; injectable so tests can drive adoption/reattach paths.
    private let currentPushToken: @Sendable (Activity<HALiveActivityAttributes>) -> Data?

    // MARK: - Init

    public init(
        pushToStartTokenStore: LiveActivityPushToStartTokenStore = .keychain,
        reportedTokenDefaults: UserDefaults? = UserDefaults(suiteName: AppConstants.AppGroupID),
        currentPushToken: @escaping @Sendable (Activity<HALiveActivityAttributes>) -> Data? = { $0.pushToken }
    ) {
        self.pushToStartTokenStore = pushToStartTokenStore
        self.reportedTokenDefaults = reportedTokenDefaults
        self.currentPushToken = currentPushToken
    }

    // MARK: - Reservation (internal — called within actor context)

    private func reserve(id: String) -> Bool {
        guard entries[id] == nil, !reserved.contains(id) else { return false }
        reserved.insert(id)
        return true
    }

    /// Confirm a reservation. If `end()` arrived while we were in-flight, immediately dismiss.
    /// If a newer state arrived while we were in-flight, apply it after confirming.
    private func confirmReservation(id: String, entry: Entry) async {
        reserved.remove(id)
        let pending = pendingState.removeValue(forKey: id)
        if cancelledReservations.remove(id) != nil {
            // end() was called before Activity.request() completed — dismiss immediately.
            entry.observationTask.cancel()
            entry.tokenReportTask?.cancel()
            await entry.activity.end(nil, dismissalPolicy: .immediate)
            return
        }
        entries[id] = entry
        if let latestState = pending {
            // A second push arrived while Activity.request() was in-flight — apply the newer state now.
            await entry.activity.update(latestState.content(after: entry.activity.content))
        }
    }

    private func cancelReservation(id: String) {
        reserved.remove(id)
        cancelledReservations.remove(id)
        pendingState.removeValue(forKey: id)
    }

    private func remove(id: String) -> Entry? {
        let entry = entries.removeValue(forKey: id)
        entry?.observationTask.cancel()
        entry?.tokenReportTask?.cancel()
        unreachableWarnedTags.remove(id)
        Self.cancelPendingTokenUploads(forTag: id)
        return entry
    }

    // MARK: - Public API

    /// Start a new Live Activity for `tag`, or update the existing one if already running.
    @discardableResult
    public func startOrUpdate(
        tag: String,
        title: String,
        serverWebhookId: String?,
        state: HALiveActivityAttributes.ContentState,
        relevanceScore: Double?,
        alert: Bool
    ) async throws -> Bool {
        // UPDATE path — activity already running with this tag
        if let existing = entries[tag] {
            let content = Update(state: state, relevanceScore: relevanceScore).content(after: existing.activity.content)
            await existing.activity.update(
                content,
                alertConfiguration: Self.alertConfiguration(alert, title: title, message: state.message)
            )
            return true
        }

        // Also check system list in case we lost track after crash/relaunch
        if let live = Activity<HALiveActivityAttributes>.activities
            .first(where: { $0.attributes.tag == tag }) {
            let content = Update(state: state, relevanceScore: relevanceScore).content(after: live.content)
            await live.update(
                content,
                alertConfiguration: Self.alertConfiguration(alert, title: title, message: state.message)
            )
            let observationTask = makeObservationTask(for: live)
            entries[tag] = Entry(activity: live, observationTask: observationTask)
            return true
        }

        // START path — guard against duplicates with reservation
        guard reserve(id: tag) else {
            if reserved.contains(tag) {
                // Activity.request() is in-flight — save this state so confirmReservation applies it.
                pendingState[tag] = Update(state: state, relevanceScore: relevanceScore).inheriting(pendingState[tag])
                Current.Log.info(
                    "LiveActivityRegistry: duplicate start for tag \(tag), will apply latest state on confirm"
                )
            }
            return true
        }

        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            cancelReservation(id: tag)
            Current.Log.info("LiveActivityRegistry: activities disabled on this device, skipping start for tag \(tag)")
            return false
        }

        let attributes = HALiveActivityAttributes(
            tag: tag,
            title: title,
            serverWebhookId: serverWebhookId,
            startedAt: Current.date().timeIntervalSince1970
        )
        let activity: Activity<HALiveActivityAttributes>

        do {
            let content = Update(state: state, relevanceScore: relevanceScore).content(after: nil)
            activity = try Activity<HALiveActivityAttributes>.request(
                attributes: attributes,
                content: content,
                pushType: .token
            )
        } catch {
            cancelReservation(id: tag)
            throw error
        }

        let observationTask = makeObservationTask(for: activity)
        await confirmReservation(id: tag, entry: Entry(activity: activity, observationTask: observationTask))
        Current.Log.verbose("LiveActivityRegistry: started activity for tag \(tag), id=\(activity.id)")
        return true
    }

    /// A non-silent update fires an ActivityKit alert (sound + haptic, and pings a paired Apple
    /// Watch) so a Live Activity refresh is noticed without dispatching a standalone banner.
    private static func alertConfiguration(
        _ alert: Bool,
        title: String,
        message: String
    ) -> AlertConfiguration? {
        guard alert else { return nil }
        return AlertConfiguration(title: "\(title)", body: "\(message)", sound: .default)
    }

    /// End and dismiss the Live Activity for `tag`.
    public func end(tag: String, dismissalPolicy: ActivityUIDismissalPolicy = .immediate) async {
        if let existing = entries[tag] {
            let activityID = existing.activity.id
            Self.markActivityEnding(activityID, isEnding: true)
            defer { Self.markActivityEnding(activityID, isEnding: false) }
            _ = remove(id: tag)
            await existing.activity.end(nil, dismissalPolicy: dismissalPolicy)
            Current.Log.verbose("LiveActivityRegistry: ended activity for tag \(tag)")
            return
        }

        // Tag is still being started (Activity.request in-flight) — mark it so confirmReservation
        // dismisses the activity immediately once the request completes.
        if reserved.contains(tag) {
            cancelledReservations.insert(tag)
            Current.Log
                .verbose("LiveActivityRegistry: end() received for in-flight tag \(tag), will dismiss on confirm")
            return
        }

        // Fallback: check system list in case we lost track
        let live = Activity<HALiveActivityAttributes>.activities.first(where: { $0.attributes.tag == tag })
        if let live {
            Self.markActivityEnding(live.id, isEnding: true)
        }
        defer {
            if let live {
                Self.markActivityEnding(live.id, isEnding: false)
            }
        }
        Self.cancelPendingTokenUploads(forTag: tag)
        if let live {
            await live.end(nil, dismissalPolicy: dismissalPolicy)
        }
    }

    private static func markActivityEnding(_ activityID: String, isEnding: Bool) {
        reportedTokenDefaultsLock.lock()
        if isEnding {
            endingActivityIDs.insert(activityID)
        } else {
            endingActivityIDs.remove(activityID)
        }
        reportedTokenDefaultsLock.unlock()
    }

    /// Re-attach observation tasks to any Live Activities that survived process termination,
    /// then sync Core: release the push token for any activity Core still thinks is live but
    /// is no longer running (e.g. it ended during an app update, so its dismissal was never
    /// observed), and re-report the push-to-start token if the system rotated it while the app
    /// was not observing (see `syncPushToStartToken`). Call this at app launch before any
    /// notification handlers are invoked.
    public func reattach() async {
        var runningTags: Set<String> = []
        // Choose the newest surviving activity per tag (by server-stamped `startedAt`) BEFORE observing
        // any of them. The snapshot order is arbitrary and duplicates exist when Core re-sent a
        // push-to-start while the app was terminated; observing a loser would report its push token to
        // Core, pointing it at an activity we are about to end. So losers are ended here, unobserved.
        var winners: [String: Activity<HALiveActivityAttributes>] = [:]
        for activity in Activity<HALiveActivityAttributes>.activities {
            let tag = activity.attributes.tag
            runningTags.insert(tag)
            guard let incumbent = winners[tag] else {
                winners[tag] = activity
                continue
            }
            let loser = startedLater(activity, than: incumbent) ? incumbent : activity
            if loser.id == incumbent.id { winners[tag] = activity }
            await discardDuplicate(loser, tag: tag)
            Current.Log.info("LiveActivityRegistry: ended older duplicate for tag \(tag) on reattach")
        }

        for (tag, winner) in winners {
            if let existing = entries[tag] {
                guard existing.activity.id != winner.id else {
                    retryUnreportedTokenIfNeeded(for: winner)
                    continue
                }
                existing.observationTask.cancel()
                existing.tokenReportTask?.cancel()
                Self.cancelPendingTokenUploads(forTag: tag)
                entries[tag] = Entry(activity: winner, observationTask: makeObservationTask(for: winner))
                await existing.activity.end(nil, dismissalPolicy: .immediate)
                Current.Log.verbose("LiveActivityRegistry: reattached newest activity for tag \(tag), id=\(winner.id)")
                continue
            }
            entries[tag] = Entry(activity: winner, observationTask: makeObservationTask(for: winner))
            Current.Log.verbose("LiveActivityRegistry: reattached newest activity for tag \(tag), id=\(winner.id)")
        }
        await releaseStaleTokens(runningTags: runningTags)
        syncPushToStartToken()
    }

    /// Forces a generation-coordinated re-report for the newest running activity carrying `tag`
    /// (for example, after an obsolete background upload may have overwritten Core's token slot).
    func repairTokenDelivery(forTag tag: String) {
        if let entry = entries[tag] {
            retryUnreportedTokenIfNeeded(for: entry.activity)
            return
        }
        let matching = Activity<HALiveActivityAttributes>.activities.filter { $0.attributes.tag == tag }
        if let newest = matching.max(by: { ($0.attributes.startedAt ?? 0) < ($1.attributes.startedAt ?? 0) }) {
            entries[tag] = Entry(activity: newest, observationTask: makeObservationTask(for: newest))
        }
    }

    /// Retry reporting the current push token through the per-activity coordinated reporter when
    /// any target server has not yet acknowledged `(activity.id, tokenHex)` (e.g. initial report,
    /// rotation, or secondary server failed while offline, or a background fallback is still queued).
    private func retryUnreportedTokenIfNeeded(for activity: Activity<HALiveActivityAttributes>) {
        guard let tokenData = currentPushToken(activity), !tokenData.isEmpty else { return }
        let tokenHex = Self.hexString(tokenData)
        let targetServers = Self.tokenTargetServers(originWebhookID: activity.attributes.serverWebhookId)
        guard !hasReportedCurrentToken(tokenHex, for: activity, to: targetServers) else { return }
        submitTokenReport(tokenHex, for: activity, forceRetry: true)
    }

    /// End a duplicate Live Activity. If we are already tracking it, cancel its observation and drop
    /// it from `entries` first, so ending it neither reports a dismissal (which would clear the
    /// surviving duplicate's token slot in Core) nor reports its push token.
    private func discardDuplicate(_ activity: Activity<HALiveActivityAttributes>, tag: String) async {
        if let tracked = entries[tag], tracked.activity.id == activity.id {
            tracked.observationTask.cancel()
            tracked.tokenReportTask?.cancel()
            Self.cancelPendingTokenUploads(forTag: tag)
            entries.removeValue(forKey: tag)
        }
        await activity.end(nil, dismissalPolicy: .immediate)
    }

    /// Tell Core to drop tokens for activities that are no longer running. Without this, an
    /// activity that ended while the app wasn't running (its `.dismissed` state unobserved)
    /// leaves Core pushing to a dead token until it expires (8 h).
    private func releaseStaleTokens(runningTags: Set<String>) async {
        let stale = reportedTokenTags().subtracting(runningTags)
        guard !stale.isEmpty else { return }
        Current.Log.verbose("LiveActivityRegistry: releasing \(stale.count) stale Live Activity token(s) at launch")
        for tag in stale {
            await reportActivityDismissed(tag: tag)
        }
    }

    /// Observe the push-to-start token stream for `HALiveActivityAttributes`.
    ///
    /// Push-to-start (iOS 17.2+) allows HA to start a Live Activity entirely via APNs
    /// without the app being in the foreground. This is best-effort (~50% success from
    /// terminated state) — the primary flow remains notification command → app starts activity.
    ///
    /// The token is stored in Keychain and reported to HA via registration update so the
    /// relay server can use it to send push-to-start APNs payloads.
    ///
    /// Call this once at app launch; the stream is infinite and self-managing. It only delivers
    /// tokens issued while the app is observing it, so a token rotated while the app was not
    /// running is picked up by `syncPushToStartToken()` instead.
    public func startObservingPushToStartToken() async {
        for await tokenData in Activity<HALiveActivityAttributes>.pushToStartTokenUpdates {
            Current.Log.verbose("LiveActivityRegistry: new push-to-start token")
            storeAndReportPushToStartToken(Self.hexString(tokenData))
        }
    }

    /// Bring the stored push-to-start token in line with the one ActivityKit holds right now.
    ///
    /// `pushToStartTokenUpdates` is not guaranteed to replay the current token when the app
    /// subscribes; across the iOS 27 upgrade it did not (#5812). The Keychain then keeps the token
    /// from before the rotation, every `updateRegistration()` keeps sending that stale value to
    /// Core, and the relay pushes every start to a token APNs no longer honours. Nothing in that
    /// chain reports an error, so the activity simply never appears. Reading `pushToStartToken`
    /// directly closes the gap. Runs from `reattach()`: at launch, on every foreground, and from
    /// the Live Activities settings "Sync with Home Assistant" button.
    ///
    /// A nil `current` is left alone: the stored token stays until the stream delivers a new one.
    func syncPushToStartToken(current: Data? = Activity<HALiveActivityAttributes>.pushToStartToken) {
        guard let tokenHex = Self.pushToStartTokenToSync(
            current: current,
            stored: pushToStartTokenStore.read()
        ) else { return }
        Current.Log.info("LiveActivityRegistry: push-to-start token changed while unobserved, re-reporting")
        storeAndReportPushToStartToken(tokenHex)
    }

    /// Persist the push-to-start token and send it to every server through a registration update.
    private func storeAndReportPushToStartToken(_ tokenHex: String) {
        pushToStartTokenStore.write(tokenHex)
        // Report to all HA servers via registration update so the token is available
        // in the HA device registry immediately.
        reportPushToStartToken(tokenHex)
    }

    /// Observe activities started remotely by ActivityKit push-to-start notifications.
    ///
    /// When APNs starts a Live Activity without launching through the notification command
    /// handler, ActivityKit delivers the created activity through this stream. Attach our
    /// normal push-token and lifecycle observers so Core can receive the per-activity token.
    public func startObservingRemoteActivityStarts() async {
        for await activity in Activity<HALiveActivityAttributes>.activityUpdates {
            let tag = activity.attributes.tag

            if let existing = entries[tag] {
                // Same activity we already track (e.g. one we started locally) — nothing to do.
                guard existing.activity.id != activity.id else { continue }

                // A different activity for a tag we already track: Core re-sent a push-to-start because
                // it had no per-activity token yet. Keep whichever was started later by the server-stamped
                // `startedAt` and end the other, so the survivor is deterministic regardless of the order
                // activityUpdates delivers a burst.
                guard startedLater(activity, than: existing.activity) else {
                    // This arrival is the older one: end it without ever observing it, so it never
                    // reports its push token to Core.
                    await activity.end(nil, dismissalPolicy: .immediate)
                    Current.Log.info(
                        "LiveActivityRegistry: dropped older duplicate for tag \(tag), keeping existing id"
                    )
                    continue
                }
                // This arrival is newer: adopt it as the tracked entry BEFORE ending the older one.
                // Cancelling the older one's observation and replacing `entries` first means its token
                // report is suppressed (see reportPushToken) and ending it fires no dismissal — Core keeps
                // the token slot the survivor repopulates.
                existing.observationTask.cancel()
                existing.tokenReportTask?.cancel()
                Self.cancelPendingTokenUploads(forTag: tag)
                entries[tag] = Entry(activity: activity, observationTask: makeObservationTask(for: activity))
                await existing.activity.end(nil, dismissalPolicy: .immediate)
                Current.Log.info(
                    "LiveActivityRegistry: collapsed older duplicate for tag \(tag), keeping id=\(activity.id)"
                )
                continue
            }

            let observationTask = makeObservationTask(for: activity)
            entries[tag] = Entry(activity: activity, observationTask: observationTask)
            Current.Log.verbose(
                "LiveActivityRegistry: observed remotely started activity for tag \(tag), id=\(activity.id)"
            )
        }
    }

    // MARK: - Public Helpers

    /// The stored push-to-start token for inclusion in registration payloads.
    /// Returns nil if the device hasn't received a token yet (pre-iOS 17.2 or not yet issued).
    public static var storedPushToStartToken: String? {
        LiveActivityPushToStartTokenStore.keychain.read()
    }

    static let pushToStartRegistrationKey = "start_live_activity_token"
    static let pushToStartTokenKeychainKey = "live_activity_push_to_start_token"

    /// The hex form of `current` when it differs from `stored`, or nil when there is nothing to sync.
    /// An absent or empty `current` never clears a stored token.
    static func pushToStartTokenToSync(current: Data?, stored: String?) -> String? {
        guard let current, !current.isEmpty else { return nil }
        let hex = hexString(current)
        return hex == stored ? nil : hex
    }

    /// APNs tokens are exchanged with Core and the relay as lowercase, zero-padded hex.
    static func hexString(_ token: Data) -> String {
        token.map { String(format: "%02x", $0) }.joined()
    }

    // MARK: - Private — Stale Date

    /// Compute the appropriate stale date for a Live Activity content update.
    ///
    /// When a countdown timer is active, set staleDate = countdownEnd + 2 s so that:
    ///   1. The system marks the activity stale shortly after the timer reaches zero,
    ///      prompting HA to send a follow-up update.
    ///   2. staleDate is never exactly equal to countdownEnd — that causes the system
    ///      to show a spinner overlay on the lock screen presentation.
    ///
    /// For non-timer activities, fall back to the standard 30-minute freshness window.
    static func staleDate(for state: HALiveActivityAttributes.ContentState) -> Date {
        if state.chronometer == true, let end = state.countdownEnd {
            // +2 s offset avoids staleDate == countdownEnd (system spinner bug).
            // max(..., now + 2) guards against a countdownEnd that is already in the past.
            return max(end.addingTimeInterval(2), Date().addingTimeInterval(2))
        }
        return Date().addingTimeInterval(kLiveActivityStaleInterval)
    }

    // MARK: - Private — Duplicate Resolution

    /// Whether `candidate` was started more recently than `current`, by the server-stamped
    /// `startedAt` (Unix epoch seconds). A missing timestamp sorts oldest; equal timestamps are
    /// not "later", so the incumbent is kept and needless duplicate churn is avoided.
    private func startedLater(
        _ candidate: Activity<HALiveActivityAttributes>,
        than current: Activity<HALiveActivityAttributes>
    ) -> Bool {
        (candidate.attributes.startedAt ?? 0) > (current.attributes.startedAt ?? 0)
    }

    // MARK: - Private — Observation

    private func makeObservationTask(for activity: Activity<HALiveActivityAttributes>) -> Task<Void, Never> {
        let tokenReader = currentPushToken
        return Task {
            await withTaskGroup(of: Void.self) { group in
                // Subscribe to `pushTokenUpdates` before sampling `currentPushToken` so a rotation
                // during attach cannot be missed or overwritten by an older snapshot.
                group.addTask {
                    await self.observePushTokens(
                        currentToken: { tokenReader(activity) },
                        makeUpdates: { activity.pushTokenUpdates },
                        for: activity
                    )
                }

                // Observe activity lifecycle — clean up and notify HA when dismissed
                group.addTask {
                    // The updates only tell of changes from here on. An activity that ended before this
                    // got to run is told by the state it is in, unless the registry ended it, which cancels
                    // this first.
                    var updates = activity.activityStateUpdates.makeAsyncIterator()
                    var nextState: ActivityState? = activity.activityState
                    while !Task.isCancelled, let state = nextState {
                        switch state {
                        case .dismissed, .ended:
                            guard !Task.isCancelled else { return }
                            await self.handleActivityEnded(activity)
                            return
                        case .active, .stale:
                            break
                        case .pending:
                            // Activity has been requested but not yet displayed — no action needed.
                            break
                        @unknown default:
                            break
                        }
                        nextState = await updates.next()
                    }
                }
            }
        }
    }

    /// Subscribes to `makeUpdates()` first and then samples `currentToken()` so a push-to-start
    /// activity's existing token is reported immediately without missing a concurrent rotation or
    /// allowing an older snapshot to overwrite a newer streamed token. Internal for tests.
    func observePushTokens<S: AsyncSequence>(
        currentToken: @escaping @Sendable () -> Data?,
        makeUpdates: @escaping @Sendable () -> S,
        for activity: Activity<HALiveActivityAttributes>
    ) async where S.Element == Data {
        let tag = activity.attributes.tag
        let (streamStarted, markStarted) = AsyncStream.makeStream(of: Void.self)

        await withTaskGroup(of: Void.self) { group in
            group.addTask {
                await self.consumePushTokenUpdates(makeUpdates: makeUpdates, markStarted: markStarted, for: activity)
            }
            group.addTask {
                for await _ in streamStarted {}
                guard !Task.isCancelled, let snapshot = currentToken(), !snapshot.isEmpty else { return }
                await self.handleSnapshotToken(Self.hexString(snapshot), for: activity)
            }
        }

        if !Task.isCancelled, entries[tag]?.activity.id == activity.id {
            await entries[tag]?.tokenReportTask?.value
        }
    }

    private func consumePushTokenUpdates<S: AsyncSequence>(
        makeUpdates: () -> S,
        markStarted: AsyncStream<Void>.Continuation,
        for activity: Activity<HALiveActivityAttributes>
    ) async where S.Element == Data {
        var iterator = makeUpdates().makeAsyncIterator()
        markStarted.finish()
        do {
            while let tokenData = try await iterator.next() {
                guard !tokenData.isEmpty else { continue }
                handleStreamToken(Self.hexString(tokenData), for: activity)
            }
        } catch where !(error is CancellationError) && !Task.isCancelled {
            Current.Log.error(
                "LiveActivityRegistry: push token stream failed for tag \(activity.attributes.tag): \(error)"
            )
        } catch {
            // Cancellation is expected when the activity is ended or superseded.
        }
    }

    private func handleStreamToken(_ tokenHex: String, for activity: Activity<HALiveActivityAttributes>) {
        let tag = activity.attributes.tag
        guard entries[tag]?.activity.id == activity.id else { return }
        entries[tag]?.hasReceivedStreamToken = true
        submitTokenReport(tokenHex, for: activity)
    }

    private func handleSnapshotToken(_ tokenHex: String, for activity: Activity<HALiveActivityAttributes>) {
        let tag = activity.attributes.tag
        guard let entry = entries[tag],
              entry.activity.id == activity.id,
              !entry.hasReceivedStreamToken else { return }
        submitTokenReport(tokenHex, for: activity)
    }

    /// Single per-activity entry point for both stream tokens and `reattach()` retries. Coordinates
    /// all reports for `tag` under one replaceable task and monotonic generation so an older retry
    /// or superseded token can never overwrite a newer one. Pass `forceRetry: true` from `reattach()`
    /// so reopening the app or tapping Sync replaces an awaited background fallback with an immediate
    /// upload.
    private func submitTokenReport(
        _ tokenHex: String,
        for activity: Activity<HALiveActivityAttributes>,
        forceRetry: Bool = false
    ) {
        let tag = activity.attributes.tag
        guard let entry = entries[tag], entry.activity.id == activity.id else { return }
        if !forceRetry, shouldSkipTokenReport(tokenHex, for: activity, entry: entry) {
            return
        }

        let generation = Current.webhooks.advanceLiveActivityGeneration(forTag: tag)
        entry.tokenReportTask?.cancel()
        if generation > 1 {
            Current.webhooks.cancelLiveActivityTokenUploads(forTag: tag, upToGeneration: generation - 1)
        }

        entries[tag]?.tokenReportGeneration = generation
        entries[tag]?.inFlightTokenHex = tokenHex
        Current.Log.verbose("LiveActivityRegistry: reporting push token for tag \(tag)")

        entries[tag]?.tokenReportTask = Task {
            await self.reportPushToken(tokenHex, for: activity, generation: generation)
            self.clearInFlightTokenIfCurrent(tag: tag, generation: generation)
        }
    }

    private func shouldSkipTokenReport(
        _ tokenHex: String,
        for activity: Activity<HALiveActivityAttributes>,
        entry: Entry
    ) -> Bool {
        if entry.inFlightTokenHex == tokenHex {
            return true
        }
        guard entry.inFlightTokenHex == nil else {
            return false
        }
        let targetServers = Self.tokenTargetServers(originWebhookID: activity.attributes.serverWebhookId)
        return hasReportedCurrentToken(tokenHex, for: activity, to: targetServers)
    }

    private func clearInFlightTokenIfCurrent(tag: String, generation: UInt64) {
        guard entries[tag]?.tokenReportGeneration == generation else { return }
        entries[tag]?.inFlightTokenHex = nil
    }

    // MARK: - Private — Webhook Reporting

    private final class CancellableTaskBox: @unchecked Sendable {
        private let lock = NSLock()
        private var task: Task<Bool, Never>?
        private var isCancelled = false

        func start(_ operation: @escaping @Sendable () async -> Bool) -> Task<Bool, Never> {
            lock.lock()
            let task = Task {
                await operation()
            }
            if isCancelled {
                task.cancel()
            }
            self.task = task
            lock.unlock()
            return task
        }

        func cancel() {
            lock.lock()
            isCancelled = true
            let current = task
            lock.unlock()
            current?.cancel()
        }
    }

    /// Report a new activity push token to the server that started the activity (or to all servers
    /// when its origin is unknown — see `tokenTargetServers`).
    /// Acquires a background task assertion before spawning the worker so a denied assertion starts
    /// zero unprotected work, and propagates caller cancellation into the worker and pending uploads
    /// without cancelling successor generations.
    @discardableResult
    func reportPushToken(
        _ tokenHex: String,
        for activity: Activity<HALiveActivityAttributes>,
        generation: UInt64? = nil
    ) async -> Bool {
        let tag = activity.attributes.tag
        guard isStillCurrent(activity: activity, generation: generation) else {
            Current.Log.info("LiveActivityRegistry: skipping token report for superseded duplicate, tag \(tag)")
            return false
        }

        let activeGeneration = resolveActiveGeneration(generation, forTag: tag)
        let targetServers = Self.tokenTargetServers(originWebhookID: activity.attributes.serverWebhookId)
        guard !targetServers.isEmpty else {
            Current.Log.warning("LiveActivityRegistry: no servers configured, skipping token report for tag \(tag)")
            return false
        }

        let workerBox = CancellableTaskBox()
        defer { workerBox.cancel() }

        let promise: Promise<Bool> = Current.backgroundTask(
            withName: BackgroundTask.liveActivityTokenReport.rawValue,
            requiringAssertion: true
        ) { _ in
            let worker = workerBox.start {
                await self.performTokenReport(
                    tokenHex,
                    for: activity,
                    targetServers: targetServers,
                    generation: activeGeneration
                )
            }
            return Promise { seal in
                Task {
                    let delivered = await worker.value
                    seal.fulfill(delivered)
                }
            }
        }

        return await withTaskCancellationHandler {
            do {
                let delivered = try await promise.asyncValue()
                return delivered && isStillCurrent(activity: activity, generation: activeGeneration)
            } catch {
                Current.Log.warning("LiveActivityRegistry: token report aborted for tag \(tag): \(error)")
                return false
            }
        } onCancel: {
            workerBox.cancel()
            Current.webhooks.cancelLiveActivityTokenUploads(forTag: tag, upToGeneration: activeGeneration)
        }
    }

    private func handleActivityEnded(_ activity: Activity<HALiveActivityAttributes>) async {
        let tag = activity.attributes.tag
        guard entries[tag]?.activity.id == activity.id else { return }
        await reportActivityDismissed(tag: tag)
        _ = remove(id: tag)
    }

    private func resolveActiveGeneration(_ generation: UInt64?, forTag tag: String) -> UInt64 {
        if let generation {
            return generation
        }
        let next = Current.webhooks.advanceLiveActivityGeneration(forTag: tag)
        entries[tag]?.tokenReportTask?.cancel()
        entries[tag]?.inFlightTokenHex = nil
        if next > 1 {
            Current.webhooks.cancelLiveActivityTokenUploads(forTag: tag, upToGeneration: next - 1)
        }
        entries[tag]?.tokenReportGeneration = next
        return next
    }

    private func performTokenReport(
        _ tokenHex: String,
        for activity: Activity<HALiveActivityAttributes>,
        targetServers: [Server],
        generation: UInt64
    ) async -> Bool {
        let tag = activity.attributes.tag
        let acknowledged = acknowledgedServerIDs(forTag: tag, activityID: activity.id, tokenHex: tokenHex)
        let pendingTargets = targetServers.filter { !acknowledged.contains(Self.acknowledgementKey(for: $0)) }
        guard !pendingTargets.isEmpty else {
            return true
        }
        let reachableServers = await Self.serversWithResolvableWebhookURL(pendingTargets)
        await Self.awaitInFlightReconciledDismissals(forTag: tag)
        guard isStillCurrent(activity: activity, generation: generation) else {
            Current.Log.info("LiveActivityRegistry: skipping token report for superseded duplicate, tag \(tag)")
            return false
        }
        guard !reachableServers.isEmpty else {
            // Without a token Core can never push an update, so the activity would sit on the Lock
            // Screen frozen on its opening state with nothing explaining why. Tell the user instead.
            Current.Log.error(
                "LiveActivityRegistry: no active URL for any target server, cannot report token for tag \(tag)"
            )
            if acknowledged.isEmpty {
                notifyTokenReportUnreachable(tag: tag)
            }
            return false
        }
        let expiresAt = Current.date()
            .addingTimeInterval(Self.pushTokenTimeToLive)
            .timeIntervalSince1970.rounded(.down)
        let request = WebhookRequest(
            type: Self.webhookTypeToken,
            data: [
                "tag": tag,
                "push_token": tokenHex,
                "expires_at": expiresAt,
            ]
        )
        let anyDelivered = await deliverTokenRequestGroup(
            request,
            tokenHex: tokenHex,
            to: reachableServers,
            for: activity,
            generation: generation
        )
        return anyDelivered && isStillCurrent(activity: activity, generation: generation)
    }

    private func deliverTokenRequestGroup(
        _ request: WebhookRequest,
        tokenHex: String,
        to servers: [Server],
        for activity: Activity<HALiveActivityAttributes>,
        generation: UInt64
    ) async -> Bool {
        let tag = activity.attributes.tag
        let activityID = activity.id
        return await withTaskGroup(of: Bool.self) { group in
            for server in servers {
                let serverKey = Self.acknowledgementKey(for: server)
                group.addTask {
                    let ok = await Self.deliverTokenRequest(
                        request,
                        to: server,
                        tag: tag,
                        generation: generation,
                        activityID: activityID
                    )
                    guard ok else { return false }
                    return await self.markTokenDelivered(
                        tokenHex,
                        for: activity,
                        serverKey: serverKey,
                        generation: generation
                    )
                }
            }
            var delivered = false
            for await result in group where result {
                delivered = true
            }
            return delivered
        }
    }

    private func markTokenDelivered(
        _ tokenHex: String,
        for activity: Activity<HALiveActivityAttributes>,
        serverKey: String,
        generation: UInt64
    ) -> Bool {
        guard isStillCurrent(activity: activity, generation: generation) else { return false }
        let tag = activity.attributes.tag
        unreachableWarnedTags.remove(tag)
        rememberReportedToken(tag: tag, activityID: activity.id, tokenHex: tokenHex, serverKey: serverKey)
        return true
    }

    private func isStillCurrent(activity: Activity<HALiveActivityAttributes>, generation: UInt64?) -> Bool {
        guard !Task.isCancelled else { return false }
        let tag = activity.attributes.tag
        guard let entry = entries[tag], entry.activity.id == activity.id else { return false }
        if let generation, entry.tokenReportGeneration != generation {
            return false
        }
        return true
    }

    /// Deliver a time-critical token report via `WebhookManager.sendLiveActivityToken`, which always
    /// attempts an immediate, bounded regular-session upload first (in both foreground and background)
    /// and falls back to the background session only on transient failure while `generation` is current.
    private static func deliverTokenRequest(
        _ request: WebhookRequest,
        to server: Server,
        tag: String,
        generation: UInt64,
        activityID: String
    ) async -> Bool {
        guard !Task.isCancelled else { return false }
        do {
            try await Current.webhooks.sendLiveActivityToken(
                server: server,
                request: request,
                tag: tag,
                generation: generation,
                activityID: activityID
            ).asyncValue()
            return true
        } catch {
            guard !Task.isCancelled, !(error is CancellationError), !error.isCancelled else { return false }
            Current.Log.warning("LiveActivityRegistry: token report failed for tag \(tag): \(error)")
            return false
        }
    }

    private static func cancelPendingTokenUploads(forTag tag: String) {
        let generation = Current.webhooks.advanceLiveActivityGeneration(forTag: tag)
        Current.webhooks.cancelLiveActivityTokenUploads(forTag: tag, upToGeneration: generation)
    }

    /// Reconciles a background-session `live_activity_token` completion that arrives after the
    /// original `reportPushToken` task (or app process) has ended. Records the token only if the
    /// generation is current and the matching activity is still running with a non-conflicting token;
    /// if an obsolete upload overwrote a live survivor on Core, invalidates that server's local
    /// acknowledgement and triggers a coordinated repair report; if no activity for `tag` remains
    /// running, persists pending cleanup and sends a coordinated dismissal off the caller queue.
    @discardableResult
    static func reconcileBackgroundTokenDelivery(
        tag: String,
        tokenHex: String,
        activityID: String?,
        isCurrentGeneration: Bool,
        server: Server,
        defaults: UserDefaults? = UserDefaults(suiteName: AppConstants.AppGroupID),
        runningActivities: [(id: String, tag: String, pushTokenHex: String?)]? = nil,
        onRepairNeeded: ((String) -> Void)? = nil
    ) -> Guarantee<Void> {
        let activities = runningActivities ?? liveActivitySnapshots()
        let endingIDs = currentEndingActivityIDs()
        let matchingForTag = activities.filter { $0.tag == tag && !endingIDs.contains($0.id) }
        let serverKey = acknowledgementKey(for: server)

        if isCurrentGeneration,
           let matched = matchingForTag.first(where: {
               matchesReconciledActivity($0, activityID: activityID, tokenHex: tokenHex)
           }) {
            let recorded = persistReportedToken(
                tag: tag,
                activityID: matched.id,
                tokenHex: tokenHex,
                serverKey: serverKey,
                allowOverwriteSameActivity: matched.pushTokenHex != nil,
                in: defaults
            )
            if !recorded {
                invalidateServerAcknowledgement(tag: tag, serverKey: serverKey, in: defaults)
                triggerSurvivorRepair(forTag: tag, onRepairNeeded: onRepairNeeded)
            }
            return .value(())
        }

        if !matchingForTag.isEmpty {
            // An obsolete upload landed while a survivor activity is running and may have overwritten
            // Core's tag slot; clear this server's acknowledgement and trigger a coordinated repair
            // unless every running activity for `tag` already carries this exact token.
            if !matchingForTag.allSatisfy({ $0.pushTokenHex == tokenHex }) {
                invalidateServerAcknowledgement(tag: tag, serverKey: serverKey, in: defaults)
                triggerSurvivorRepair(forTag: tag, onRepairNeeded: onRepairNeeded)
            }
            return .value(())
        }

        return dispatchReconciledDismissal(
            tag: tag,
            server: server,
            serverKey: serverKey,
            expectedActivityID: activityID,
            hasInjectedActivities: runningActivities != nil,
            defaults: defaults
        )
    }

    private static func liveActivitySnapshots() -> [(id: String, tag: String, pushTokenHex: String?)] {
        Activity<HALiveActivityAttributes>.activities.map {
            (id: $0.id, tag: $0.attributes.tag, pushTokenHex: $0.pushToken.map(hexString))
        }
    }

    private static func triggerSurvivorRepair(forTag tag: String, onRepairNeeded: ((String) -> Void)?) {
        if let onRepairNeeded {
            onRepairNeeded(tag)
            return
        }
        Task {
            await (Current.liveActivityRegistry as? LiveActivityRegistry)?.repairTokenDelivery(forTag: tag)
        }
    }

    private static func dispatchReconciledDismissal(
        tag: String,
        server: Server,
        serverKey: String,
        expectedActivityID: String?,
        hasInjectedActivities: Bool,
        defaults: UserDefaults?
    ) -> Guarantee<Void> {
        guard persistTagForPendingDismissal(
            tag: tag,
            serverKey: serverKey,
            expectedActivityID: expectedActivityID,
            in: defaults
        ) else { return .value(()) }

        let (guarantee, seal) = Guarantee<Void>.pending()
        let dismissalID = UUID()
        registerReconciledDismissal(id: dismissalID, guarantee: guarantee, forTag: tag)
        let dismiss = WebhookRequest(type: webhookTypeDismissed, data: ["tag": tag])
        let webhooks = Current.webhooks

        // Dispatch off `WebhookManager.dataQueue` so `sendEphemeral` -> `backgroundTask` (`main.sync`)
        // cannot AB-BA deadlock with main-thread calls to `advanceLiveActivityGeneration`.
        DispatchQueue.global(qos: .utility).async {
            guard shouldSendReconciledDismissal(
                tag: tag,
                expectedActivityID: expectedActivityID,
                hasInjectedActivities: hasInjectedActivities,
                defaults: defaults
            ) else {
                finishReconciledDismissal(id: dismissalID, forTag: tag, seal: seal)
                return
            }
            webhooks.sendEphemeral(server: server, request: dismiss).done {
                clearReportedToken(
                    tag: tag,
                    serverKey: serverKey,
                    expectedActivityID: expectedActivityID,
                    in: defaults
                )
            }.catch { error in
                Current.Log.verbose(
                    "LiveActivityRegistry: reconciled dismiss failed for tag \(tag), will retry: \(error)"
                )
            }.finally {
                finishReconciledDismissal(id: dismissalID, forTag: tag, seal: seal)
            }
        }
        return guarantee
    }

    private static func shouldSendReconciledDismissal(
        tag: String,
        expectedActivityID: String?,
        hasInjectedActivities: Bool,
        defaults: UserDefaults?
    ) -> Bool {
        if !hasInjectedActivities {
            let endingIDs = currentEndingActivityIDs()
            let hasReplacement = liveActivitySnapshots().contains { $0.tag == tag && !endingIDs.contains($0.id) }
            if hasReplacement {
                return false
            }
        }
        guard let defaults else { return true }
        reportedTokenDefaultsLock.lock()
        defer { reportedTokenDefaultsLock.unlock() }
        let records = defaults.dictionary(forKey: reportedTokenRecordsKey) ?? [:]
        guard let record = records[tag] as? [String: Any] else { return true }
        return !isDifferentActivity(record: record, expectedActivityID: expectedActivityID)
    }

    private static func registerReconciledDismissal(id: UUID, guarantee: Guarantee<Void>, forTag tag: String) {
        reportedTokenDefaultsLock.lock()
        inFlightReconciledDismissals[tag, default: [:]][id] = guarantee
        reportedTokenDefaultsLock.unlock()
    }

    private static func finishReconciledDismissal(id: UUID, forTag tag: String, seal: (Void) -> Void) {
        reportedTokenDefaultsLock.lock()
        inFlightReconciledDismissals[tag]?.removeValue(forKey: id)
        if inFlightReconciledDismissals[tag]?.isEmpty == true {
            inFlightReconciledDismissals.removeValue(forKey: tag)
        }
        reportedTokenDefaultsLock.unlock()
        seal(())
    }

    private final class CancellableWaitBox: @unchecked Sendable {
        private let lock = NSLock()
        private var continuation: CheckedContinuation<Void, Never>?
        private var finished = false

        func wait(_ cont: CheckedContinuation<Void, Never>, cancelled: Bool, onReady: () -> Void) {
            lock.lock()
            if finished || cancelled {
                finished = true
                lock.unlock()
                cont.resume()
                return
            }
            continuation = cont
            lock.unlock()
            onReady()
        }

        func finish() {
            lock.lock()
            guard !finished else {
                lock.unlock()
                return
            }
            finished = true
            let pending = continuation
            continuation = nil
            lock.unlock()
            pending?.resume()
        }
    }

    static func awaitInFlightReconciledDismissals(forTag tag: String) async {
        let pending = currentReconciledDismissals(forTag: tag)
        for dismissal in pending {
            guard !Task.isCancelled else { return }
            let box = CancellableWaitBox()
            await withTaskCancellationHandler {
                await withCheckedContinuation { continuation in
                    box.wait(continuation, cancelled: Task.isCancelled) {
                        dismissal.done { box.finish() }
                    }
                }
            } onCancel: {
                box.finish()
            }
        }
    }

    private static func currentReconciledDismissals(forTag tag: String) -> [Guarantee<Void>] {
        reportedTokenDefaultsLock.lock()
        defer { reportedTokenDefaultsLock.unlock() }
        return inFlightReconciledDismissals[tag].map { Array($0.values) } ?? []
    }

    private static func currentEndingActivityIDs() -> Set<String> {
        reportedTokenDefaultsLock.lock()
        defer { reportedTokenDefaultsLock.unlock() }
        return endingActivityIDs
    }

    private static func matchesReconciledActivity(
        _ activity: (id: String, tag: String, pushTokenHex: String?),
        activityID: String?,
        tokenHex: String
    ) -> Bool {
        let idMatches = activityID == nil || activity.id == activityID
        let tokenMatches = activity.pushTokenHex == nil || activity.pushTokenHex == tokenHex
        return idMatches && tokenMatches
    }

    /// The server(s) a per-activity push token should be reported to. An activity is owned by the
    /// single server that started it, whose `webhook_id` the relay/handler records in the attributes,
    /// so only that server should receive the token. Two cases fall back to every server, so a token
    /// is never silently dropped (no worse than before this was scoped): activities created before
    /// the origin was recorded carry no `webhook_id`, and an origin id that matches no current server
    /// (its server was removed, or the id is unrecognised).
    static func tokenTargetServers(originWebhookID: String?) -> [Server] {
        let allServers = Current.servers.all
        guard let originWebhookID else { return allServers }
        let matches = allServers.filter { $0.info.connection.webhookID == originWebhookID }
        if !matches.isEmpty { return matches }
        // Don't log the raw webhook id — it routes/authenticates webhook calls and is sensitive.
        if !allServers.isEmpty {
            Current.Log.warning("LiveActivityRegistry: no server matches the activity origin; reporting token to all")
        }
        return allServers
    }

    /// The subset of `servers` whose webhook URL resolves right now. A server with no usable URL
    /// (connection security level rules it out, or the internal URL can't be picked because
    /// location permission isn't "Always") makes the webhook fail with `noActiveURL`, so the token
    /// never reaches Core.
    static func serversWithResolvableWebhookURL(_ servers: [Server]) async -> [Server] {
        // Refresh once for the whole set: `Server.webhookURL()` refreshes on every call, so asking it
        // per server would repeat the same SSID lookup for each configured server.
        await Current.connectivity.refreshNetworkInformation()
        return servers.filter { $0.webhookURLUsingLastKnownNetworkState() != nil }
    }

    /// Tell the user, through an ordinary local notification, that this Live Activity won't receive
    /// updates. Sent at most once per tag while the process lives; a later successful token report
    /// clears the tag so a recurrence warns again.
    private func notifyTokenReportUnreachable(tag: String) {
        guard unreachableWarnedTags.insert(tag).inserted else { return }
        Current.notificationDispatcher.send(.init(
            id: .liveActivityTokenUnreachable,
            title: L10n.LiveActivity.TokenUnreachable.title,
            body: L10n.LiveActivity.TokenUnreachable.body,
            sound: .default
        ))
    }

    /// Notify HA servers that the Live Activity was dismissed or ended externally.
    /// This allows HA to stop sending APNs updates for this activity.
    private func reportActivityDismissed(tag: String) async {
        Self.cancelPendingTokenUploads(forTag: tag)
        let request = WebhookRequest(
            type: Self.webhookTypeDismissed,
            data: [
                "tag": tag,
            ]
        )
        let sends = Current.servers.all.map { Current.webhooks.sendEphemeral(server: $0, request: request) }
        // Forget the tag only once every server confirms the release. If any send fails (e.g. the
        // device is offline when the activity ends), keep it so reattach() retries on next launch.
        when(fulfilled: sends).done { [weak self] in
            Task { await self?.forgetReportedTokenTag(tag) }
        }.catch { error in
            Current.Log.verbose("LiveActivityRegistry: dismiss not confirmed for tag \(tag), will retry: \(error)")
        }
    }

    /// Report the push-to-start token to all HA servers via registration update.
    /// HA stores this alongside the FCM push token in the device registry.
    /// Fire-and-forget: errors are logged but do not block the token observation loop.
    private func reportPushToStartToken(_ tokenHex: String) {
        for api in Current.apis {
            api.updateRegistration().catch { error in
                Current.Log.error("LiveActivityRegistry: failed to report push-to-start token: \(error)")
            }
        }
    }

    // MARK: - Private — Reported-token bookkeeping (App Group)

    /// Tags we currently hold a per-activity push token for in Core. Persisted across launches
    /// so `reattach()` can release tokens for activities that ended while the app wasn't running.
    static let reportedTokenTagsKey = "liveActivityReportedTokenTags"
    static let reportedTokenRecordsKey = "liveActivityReportedTokenRecords"
    private static let reportedTokenDefaultsLock = NSLock()
    private static var endingActivityIDs: Set<String> = []
    private static var inFlightReconciledDismissals: [String: [UUID: Guarantee<Void>]] = [:]

    /// Identifies a server's current webhook registration without writing raw `webhookID` values
    /// into plain UserDefaults, so re-registering a server invalidates earlier acknowledgements.
    static func acknowledgementKey(for server: Server) -> String {
        let digest = SHA256.hash(data: Data(server.info.connection.webhookID.utf8))
        let hash = digest.map { String(format: "%02x", $0) }.joined()
        return "\(server.identifier.rawValue):\(hash)"
    }

    /// Whether Core holds a push token for the Live Activity with `tag`, so an end it re-sends
    /// through APNs reaches the activity while the app is suspended. Readable from the extensions.
    static func hasReportedToken(forTag tag: String) -> Bool {
        let defaults = UserDefaults(suiteName: AppConstants.AppGroupID)
        return defaults?.stringArray(forKey: reportedTokenTagsKey)?.contains(tag) == true
    }

    private func acknowledgedServerIDs(forTag tag: String, activityID: String, tokenHex: String) -> Set<String> {
        Self.reportedTokenDefaultsLock.lock()
        defer { Self.reportedTokenDefaultsLock.unlock() }
        let records = reportedTokenDefaults?.dictionary(forKey: Self.reportedTokenRecordsKey) ?? [:]
        return Self.existingAcknowledgedServerIDs(in: records, tag: tag, activityID: activityID, tokenHex: tokenHex)
    }

    private static func existingAcknowledgedServerIDs(
        in records: [String: Any],
        tag: String,
        activityID: String,
        tokenHex: String
    ) -> Set<String> {
        guard let record = records[tag] as? [String: Any],
              record["activityID"] as? String == activityID,
              record["tokenHex"] as? String == tokenHex,
              let serverIDs = record["serverIDs"] as? [String] else {
            return []
        }
        return Set(serverIDs)
    }

    private func hasReportedCurrentToken(
        _ tokenHex: String,
        for activity: Activity<HALiveActivityAttributes>,
        to targetServers: [Server]
    ) -> Bool {
        guard !targetServers.isEmpty else { return false }
        let acknowledged = acknowledgedServerIDs(
            forTag: activity.attributes.tag,
            activityID: activity.id,
            tokenHex: tokenHex
        )
        return Set(targetServers.map(Self.acknowledgementKey(for:))).isSubset(of: acknowledged)
    }

    private func reportedTokenTags() -> Set<String> {
        Self.reportedTokenDefaultsLock.lock()
        defer { Self.reportedTokenDefaultsLock.unlock() }
        guard let defaults = reportedTokenDefaults else { return [] }
        return Set(defaults.stringArray(forKey: Self.reportedTokenTagsKey) ?? [])
    }

    private func rememberReportedToken(tag: String, activityID: String, tokenHex: String, serverKey: String) {
        Self.persistReportedToken(
            tag: tag,
            activityID: activityID,
            tokenHex: tokenHex,
            serverKey: serverKey,
            in: reportedTokenDefaults
        )
    }

    private static func hasConflictingRecordedToken(
        in records: [String: Any],
        tag: String,
        activityID: String,
        tokenHex: String
    ) -> Bool {
        guard let existing = records[tag] as? [String: Any],
              existing["activityID"] as? String == activityID,
              let existingToken = existing["tokenHex"] as? String else {
            return false
        }
        return existingToken != tokenHex
    }

    @discardableResult
    private static func persistReportedToken(
        tag: String,
        activityID: String,
        tokenHex: String,
        serverKey: String,
        allowOverwriteSameActivity: Bool = true,
        in defaults: UserDefaults?
    ) -> Bool {
        guard let defaults else { return true }
        reportedTokenDefaultsLock.lock()
        defer { reportedTokenDefaultsLock.unlock() }
        var records = defaults.dictionary(forKey: reportedTokenRecordsKey) ?? [:]
        if !allowOverwriteSameActivity,
           hasConflictingRecordedToken(in: records, tag: tag, activityID: activityID, tokenHex: tokenHex) {
            return false
        }
        var tags = Set(defaults.stringArray(forKey: reportedTokenTagsKey) ?? [])
        if tags.insert(tag).inserted {
            defaults.set(Array(tags), forKey: reportedTokenTagsKey)
        }
        var serverKeys = existingAcknowledgedServerIDs(
            in: records,
            tag: tag,
            activityID: activityID,
            tokenHex: tokenHex
        )
        serverKeys.insert(serverKey)
        records[tag] = [
            "activityID": activityID,
            "tokenHex": tokenHex,
            "serverIDs": Array(serverKeys).sorted(),
        ]
        defaults.set(records, forKey: reportedTokenRecordsKey)
        return true
    }

    private static func invalidateServerAcknowledgement(tag: String, serverKey: String, in defaults: UserDefaults?) {
        guard let defaults else { return }
        reportedTokenDefaultsLock.lock()
        defer { reportedTokenDefaultsLock.unlock() }
        guard var records = defaults.dictionary(forKey: reportedTokenRecordsKey),
              var record = records[tag] as? [String: Any],
              var serverKeys = record["serverIDs"] as? [String] else {
            return
        }
        serverKeys.removeAll { $0 == serverKey }
        record["serverIDs"] = serverKeys
        records[tag] = record
        defaults.set(records, forKey: reportedTokenRecordsKey)
    }

    private static func isDifferentActivity(record: [String: Any], expectedActivityID: String?) -> Bool {
        guard let recordedActivityID = record["activityID"] as? String else {
            return false
        }
        return recordedActivityID != expectedActivityID
    }

    private static func persistTagForPendingDismissal(
        tag: String,
        serverKey: String,
        expectedActivityID: String?,
        in defaults: UserDefaults?
    ) -> Bool {
        guard let defaults else { return true }
        reportedTokenDefaultsLock.lock()
        defer { reportedTokenDefaultsLock.unlock() }
        var records = defaults.dictionary(forKey: reportedTokenRecordsKey) ?? [:]
        var record = records[tag] as? [String: Any] ?? [:]
        if isDifferentActivity(record: record, expectedActivityID: expectedActivityID) {
            return false
        }
        var tags = Set(defaults.stringArray(forKey: reportedTokenTagsKey) ?? [])
        if tags.insert(tag).inserted {
            defaults.set(Array(tags), forKey: reportedTokenTagsKey)
        }
        var serverKeys = Set(record["serverIDs"] as? [String] ?? [])
        serverKeys.insert(serverKey)
        record["serverIDs"] = Array(serverKeys).sorted()
        records[tag] = record
        defaults.set(records, forKey: reportedTokenRecordsKey)
        return true
    }

    private static func clearReportedToken(
        tag: String,
        serverKey: String? = nil,
        expectedActivityID: String? = nil,
        in defaults: UserDefaults?
    ) {
        guard let defaults else { return }
        reportedTokenDefaultsLock.lock()
        defer { reportedTokenDefaultsLock.unlock() }
        if let serverKey, keepTagIfOtherServersRemain(
            tag: tag,
            removingServerKey: serverKey,
            expectedActivityID: expectedActivityID,
            in: defaults
        ) {
            return
        }
        var tags = Set(defaults.stringArray(forKey: reportedTokenTagsKey) ?? [])
        if tags.remove(tag) != nil {
            defaults.set(Array(tags), forKey: reportedTokenTagsKey)
        }
        if var records = defaults.dictionary(forKey: reportedTokenRecordsKey),
           records.removeValue(forKey: tag) != nil {
            defaults.set(records, forKey: reportedTokenRecordsKey)
        }
    }

    private static func keepTagIfOtherServersRemain(
        tag: String,
        removingServerKey serverKey: String,
        expectedActivityID: String?,
        in defaults: UserDefaults
    ) -> Bool {
        guard var records = defaults.dictionary(forKey: reportedTokenRecordsKey),
              var record = records[tag] as? [String: Any] else {
            return false
        }
        if isDifferentActivity(record: record, expectedActivityID: expectedActivityID) {
            return true
        }
        guard var serverKeys = record["serverIDs"] as? [String] else {
            return false
        }
        serverKeys.removeAll { $0 == serverKey }
        guard !serverKeys.isEmpty else {
            return false
        }
        record["serverIDs"] = serverKeys
        records[tag] = record
        defaults.set(records, forKey: reportedTokenRecordsKey)
        return true
    }

    private func forgetReportedTokenTag(_ tag: String) {
        Self.clearReportedToken(tag: tag, in: reportedTokenDefaults)
    }
}
#endif
