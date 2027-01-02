import HAKit
import HAKit_PromiseKit
import PromiseKit
import UserNotifications

public protocol LocalPushManagerDelegate: AnyObject {
    func localPushManager(
        _ manager: LocalPushManager,
        didReceiveRemoteNotification userInfo: [AnyHashable: Any]
    )

    /// Return `true` when an in-process delegate (Mac Catalyst / Simulator direct local push) already
    /// handled this notification (e.g. a kiosk remote command) and `LocalPushManager` should confirm
    /// receipt without scheduling a local notification banner (avoiding both background banners and
    /// duplicate execution in `willPresent`). Out-of-process extensions like `PushProvider` keep the
    /// default `false` so local notifications still reach the foreground app's `willPresent` delegate.
    func localPushManager(
        _ manager: LocalPushManager,
        shouldSuppressNotification content: UNNotificationContent,
        identifier: String
    ) -> Bool
}

public extension LocalPushManagerDelegate {
    func localPushManager(
        _ manager: LocalPushManager,
        shouldSuppressNotification content: UNNotificationContent,
        identifier: String
    ) -> Bool {
        false
    }
}

public class LocalPushManager {
    public let server: Server
    public weak var delegate: LocalPushManagerDelegate?
    private let notificationCommunicationDecorator: NotificationCommunicationDecorator

    public static let stateDidChange: Notification.Name = .init(rawValue: "LocalPushManagerStateDidChange")

    public enum State: Equatable, Codable {
        case establishing
        case unavailable
        case available(received: Int)

        mutating func increment(by count: Int = 1) {
            switch self {
            case .establishing, .unavailable:
                self = .available(received: count)
            case let .available(received: originalCount):
                self = .available(received: originalCount + count)
            }
        }

        private enum PrimitiveState: String, Codable {
            case establishing
            case unavailable
            case available
        }

        private var primitiveState: PrimitiveState {
            switch self {
            case .establishing: return .establishing
            case .unavailable: return .unavailable
            case .available: return .available
            }
        }

        private var primitiveCount: Int? {
            switch self {
            case let .available(received: count): return count
            case .unavailable, .establishing: return nil
            }
        }

        private enum CodingKeys: CodingKey {
            case primitive
            case count
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(primitiveState, forKey: .primitive)
            try container.encode(primitiveCount, forKey: .count)
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let primitiveState = try container.decode(PrimitiveState.self, forKey: .primitive)
            let primitiveCount = try container.decode(Int?.self, forKey: .count)

            switch primitiveState {
            case .establishing: self = .establishing
            case .unavailable: self = .unavailable
            case .available: self = .available(received: primitiveCount ?? 0)
            }
        }
    }

    public var state: State = .establishing {
        didSet {
            if case let .available(received) = state {
                receivedCountAcrossReconnects = received
            }
            NotificationCenter.default.post(name: Self.stateDidChange, object: self)
            reportTransitionIfNeeded(from: oldValue, to: state)
        }
    }

    private var receivedCountAcrossReconnects = 0
    private var pendingTransitionReason: String?
    private var connectionStateToken: NSObjectProtocol?
    private var settledRegistrationToken: NSObjectProtocol?
    private var tokens = [HACancellable]()

    #if os(iOS) && !targetEnvironment(macCatalyst)
    /// Live Activity pushes whose confirm waits on the app's reply; see the tracker for the flow.
    let liveActivityConfirms = LiveActivityLocalPushConfirmTracker()
    #endif

    public init(
        server: Server,
        notificationCommunicationDecorator: NotificationCommunicationDecorator =
            NotificationCommunicationDecoratorImpl()
    ) {
        self.server = server
        self.notificationCommunicationDecorator = notificationCommunicationDecorator

        #if os(iOS) && !targetEnvironment(macCatalyst)
        liveActivityConfirms.confirm = { [weak self] confirmID in
            self?.sendConfirm(confirmID: confirmID).cauterize()
        }
        liveActivityConfirms.reopenChannel = { [weak self] in
            self?.reopenSubscription()
        }
        #endif

        updateSubscription()
        tokens.append(server.observe { [weak self] _ in
            self?.updateSubscription()
        })
        self.settledRegistrationToken = NotificationCenter.default.addObserver(
            forName: RegistrationOwnership.didSettleRegistration,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self, notification.object as? Identifier<Server> == server.identifier else { return }
            updateSubscription()
        }
    }

    deinit {
        invalidate()
        tokens.forEach { $0.cancel() }
    }

    public func invalidate() {
        cancelSubscriptionRetry()
        if let subscription {
            Current.Log.info("cancelling")
            subscription.cancel()
        } else {
            Current.Log.info("no active subscription")
        }
        if let connectionStateToken {
            NotificationCenter.default.removeObserver(connectionStateToken)
            self.connectionStateToken = nil
        }
        if let settledRegistrationToken {
            NotificationCenter.default.removeObserver(settledRegistrationToken)
            self.settledRegistrationToken = nil
        }
        NotificationCenter.default.removeObserver(self)
    }

    var add: (UNNotificationRequest) -> Promise<Void> = { request in
        Promise<Void> { seal in
            UNUserNotificationCenter.current().add(request, withCompletionHandler: seal.resolve)
        }
    }

    struct SubscriptionInstance {
        let token: HACancellable
        let webhookID: String

        func cancel() {
            Current.Log.info("cancelling subscription")
            token.cancel()
        }
    }

    private var subscription: SubscriptionInstance?

    /// How long to wait before each new attempt at a subscription the server didn't know yet; the last
    /// one repeats. Replaceable in tests.
    var subscriptionRetryDelays: [TimeInterval] = [5, 10, 30, 60, 300]
    private var subscriptionRetryCount = 0
    private var subscriptionRetryTask: Task<Void, Never>?

    private func updateSubscription() {
        // Subscribing takes the channel over from the registration's device, so it waits until it is this device's.
        guard !RegistrationOwnership().isRegisteredByAnotherDevice(server) else {
            Current.Log
                .info("not subscribing to local push for \(server.identifier): its registration is another device's")
            subscription?.cancel()
            subscription = nil
            return
        }

        let webhookID = server.info.connection.webhookID

        guard webhookID != subscription?.webhookID else {
            // webhookID hasn't changed, so we don't need to reset
            return
        }
        subscription?.cancel()
        cancelSubscriptionRetry()

        guard let connection = Current.api(for: server)?.connection else {
            Current.Log.error("No API available to update subscription")
            return
        }

        observeConnectionState(of: connection)

        subscription = .init(
            token: connection.subscribe(
                to: .localPush(webhookID: webhookID, serverVersion: server.info.version),
                initiated: { [weak self] result in
                    self?.handle(initiated: result.map { _ in () })
                }, handler: { [weak self] _, value in
                    self?.handle(event: value)
                }
            ),
            webhookID: webhookID
        )
    }

    /// Re-open the channel. The server tears the previous one down first, which re-sends every
    /// push it has not had confirmed through APNs, then registers the new one in the same request.
    private func reopenSubscription() {
        Current.Log.info("re-opening local push channel")
        subscription?.cancel()
        subscription = nil
        updateSubscription()
    }

    private func handle(initiated result: Swift.Result<Void, HAError>) {
        switch result {
        case let .failure(error):
            Current.Log.error("failed to subscribe to notifications: \(error)")
            pendingTransitionReason = String(describing: error)
            state = .unavailable
            if Self.isCommandNotLoadedYet(error) {
                scheduleSubscriptionRetry()
            } else {
                cancelSubscriptionRetry()
            }
        case .success:
            Current.Log.info("started")
            cancelSubscriptionRetry()
            subscriptionRetryCount = 0
            state = .available(received: receivedCountAcrossReconnects)
        }
    }

    /// While Home Assistant starts it accepts connections before `mobile_app` has loaded, and until then
    /// it answers the subscription with this error. The connection stays up, so nothing else would
    /// bring the subscription back.
    private static func isCommandNotLoadedYet(_ error: HAError) -> Bool {
        guard case let .external(externalError) = error else { return false }
        return externalError.code == "unknown_command"
    }

    private func scheduleSubscriptionRetry() {
        cancelSubscriptionRetry()
        guard let lastDelay = subscriptionRetryDelays.last else { return }
        let delay = subscriptionRetryCount < subscriptionRetryDelays.count
            ? subscriptionRetryDelays[subscriptionRetryCount]
            : lastDelay
        subscriptionRetryCount += 1
        Current.Log.info("retrying local push subscription in \(delay)s")
        subscriptionRetryTask = Task { @MainActor [weak self] in
            guard await (try? Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))) != nil,
                  !Task.isCancelled else { return }
            self?.reopenSubscription()
        }
    }

    private func cancelSubscriptionRetry() {
        subscriptionRetryTask?.cancel()
        subscriptionRetryTask = nil
    }

    private func observeConnectionState(of connection: HAConnection) {
        if let connectionStateToken {
            NotificationCenter.default.removeObserver(connectionStateToken)
        }
        connectionStateToken = NotificationCenter.default.addObserver(
            forName: HAConnectionState.didTransitionToStateNotification,
            object: connection,
            queue: nil
        ) { [weak self, weak connection] _ in
            guard let self, let connection else { return }
            handle(connectionState: connection.state)
        }
    }

    private func handle(connectionState: HAConnectionState) {
        guard case let .disconnected(reason) = connectionState, case .available = state else {
            return
        }
        Current.Log.info("connection dropped while subscribed: \(reason)")
        pendingTransitionReason = Self.describe(disconnectReason: reason)
        state = .unavailable
    }

    private static func describe(disconnectReason reason: HAConnectionState.DisconnectReason) -> String {
        switch reason {
        case .disconnected:
            return "disconnected"
        case let .waitingToReconnect(lastError, _, retryCount):
            if let lastError {
                return "\(lastError.localizedDescription) (retry \(retryCount))"
            }
            return "waiting to reconnect (retry \(retryCount))"
        case .rejected:
            return "connection rejected"
        }
    }

    private func reportTransitionIfNeeded(from oldState: State, to newState: State) {
        let reason = pendingTransitionReason
        pendingTransitionReason = nil

        let wasAvailable: Bool
        if case .available = oldState {
            wasAvailable = true
        } else {
            wasAvailable = false
        }
        let isAvailable: Bool
        if case .available = newState {
            isAvailable = true
        } else {
            isAvailable = false
        }
        guard wasAvailable != isAvailable else { return }

        let serverName = server.info.name
        let title: String
        let body: String
        if isAvailable {
            title = L10n.LocalPush.StateNotification.Connected.title
            body = L10n.LocalPush.StateNotification.Connected.body(serverName)
        } else {
            title = L10n.LocalPush.StateNotification.Disconnected.title
            body = L10n.LocalPush.StateNotification.Disconnected.body(serverName, reason ?? "unknown")
        }

        Current.clientEventStore.addEvent(ClientEvent(
            text: title,
            type: .notification,
            payload: [
                "server_id": server.identifier.rawValue,
                "server_name": serverName,
                "reason": reason ?? "",
                "received": receivedCountAcrossReconnects,
            ]
        ))
        Current.notificationDispatcher.send(.init(id: .localPushStateChanged, title: title, body: body))
    }

    private func handle(event: LocalPushEvent) {
        Current.Log.debug("handling \(event)")

        state.increment()

        let baseContent = event.content(server: server)
        var userInfo = baseContent.userInfo
        let isLiveActivity = Self.isLiveActivityCommand(userInfo)
        let liveActivityTag = isLiveActivity
            ? Self.liveActivityTag(in: userInfo)
            : Self.liveActivityEndTag(in: userInfo)
        let deferredConfirmID = deferrableConfirmID(for: event, liveActivityTag: liveActivityTag)
        if let deferredConfirmID {
            // Rides along with the hand-off so the app can report the outcome of this exact push.
            userInfo[Self.confirmIDUserInfoKey] = deferredConfirmID
        }

        Current.notificationHistoryStore.record(NotificationHistoryEntry(
            content: baseContent,
            kind: isLiveActivity ? .liveActivityLocal : .local
        ))

        delegate?.localPushManager(self, didReceiveRemoteNotification: userInfo)

        guard let api = Current.api(for: server) else {
            Current.Log.error("No API available to handle local push event")
            return
        }

        let confirmReceipt: () -> Promise<Void> = { [weak self] in
            guard let self, let confirmID = event.confirmID else { return .value(()) }
            return sendConfirm(confirmID: confirmID)
        }

        if isLiveActivity {
            handleLiveActivity(
                deferredConfirmID: deferredConfirmID,
                tag: liveActivityTag,
                confirmReceipt: confirmReceipt
            )
            return
        }

        if Self.isCommand(userInfo) {
            Current.Log.info("local push: handled as command, suppressing banner")
            #if os(iOS) && !targetEnvironment(macCatalyst)
            if let deferredConfirmID, let liveActivityTag {
                // The app ends the Live Activity; without its reply the channel is re-opened and the
                // server re-sends the end through APNs, which reaches the activity by its push token.
                // Tracking it also confirms a start for the same tag still waiting on the app.
                Current.Log.info("local push: Live Activity end, confirm deferred to the app")
                liveActivityConfirms.track(confirmID: deferredConfirmID, tag: liveActivityTag)
                return
            }
            if let tag = Self.liveActivityTag(in: userInfo) {
                // An end for a tag whose start is still waiting on the app makes that start moot.
                liveActivityConfirms.confirmSuperseded(tag: tag)
            }
            #endif
            confirmReceipt().cauterize()
            return
        }

        if delegate?.localPushManager(
            self,
            shouldSuppressNotification: baseContent,
            identifier: event.identifier
        ) == true {
            Current.Log.info("local push: handled by delegate, suppressing banner")
            confirmReceipt().cauterize()
            return
        }

        Task { [add, notificationCommunicationDecorator] in
            var content = await withCheckedContinuation { continuation in
                Current.notificationAttachmentManager.content(from: baseContent, api: api).done {
                    continuation.resume(returning: $0)
                }
            }
            if let sender = NotificationSenderParser.parse(from: content) {
                content = await notificationCommunicationDecorator.decorate(
                    content: content,
                    sender: sender,
                    api: api
                )
            }
            add(UNNotificationRequest(
                identifier: event.identifier,
                content: content,
                trigger: nil
            )).then {
                confirmReceipt()
            }.done {
                Current.Log.info("added local notification")
            }.catch { error in
                Current.Log.error("failed to add local notification: \(error)")
            }
        }
    }

    static let confirmIDUserInfoKey = "hass_confirm_id"

    private func handleLiveActivity(
        deferredConfirmID: String?,
        tag: String?,
        confirmReceipt: () -> Promise<Void>
    ) {
        // A live update only starts/updates the Live Activity via the delegate, silent or not; it
        // never surfaces a standalone banner (the widget is the only visual feedback, matching
        // NotificationManager.willPresent).
        #if os(iOS) && !targetEnvironment(macCatalyst)
        if let deferredConfirmID, let tag {
            // The app can only show it while in the foreground, so the confirm waits for the app's
            // reply; without one the channel is re-opened and the server re-sends the push through
            // APNs, where push-to-start reaches a backgrounded app.
            Current.Log.info("local push: Live Activity command, confirm deferred to the app")
            liveActivityConfirms.track(confirmID: deferredConfirmID, tag: tag)
            return
        }
        #endif
        Current.Log.info("local push: Live Activity command, updating activity only")
        confirmReceipt().cauterize()
    }

    /// The confirm to hold back until the app reports whether it showed or ended the Live Activity,
    /// or nil when the push should be confirmed right away: only the extension hands off to the
    /// app, the server can only re-send through APNs when the registration has remote push, and a
    /// push without a tag never becomes an activity.
    private func deferrableConfirmID(for event: LocalPushEvent, liveActivityTag: String?) -> String? {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        guard Current.isAppExtension, Current.settingsStore.pushID != nil, liveActivityTag != nil else {
            return nil
        }
        return event.confirmID
        #else
        return nil
        #endif
    }

    private func sendConfirm(confirmID: String) -> Promise<Void> {
        guard let webhookID = subscription?.webhookID, let api = Current.api(for: server) else {
            return .value(())
        }
        return api.connection.send(.localPushConfirm(
            webhookID: webhookID,
            confirmID: confirmID
        )).promise.map { _ in () }
    }

    private static func liveActivityTag(in userInfo: [AnyHashable: Any]) -> String? {
        guard let hadict = userInfo["homeassistant"] as? [String: Any],
              let tag = hadict["tag"] as? String, !tag.isEmpty else { return nil }
        return tag
    }

    /// The tag of a `clear_notification` that ends a running Live Activity. Only an activity whose
    /// push token Core holds counts: that is what lets an APNs re-send end it while the app is
    /// suspended, and it keeps clears of ordinary notifications from waiting on the app.
    private static func liveActivityEndTag(in userInfo: [AnyHashable: Any]) -> String? {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        guard #available(iOS 17.2, macOS 14.2, *),
              let hadict = userInfo["homeassistant"] as? [String: Any],
              (hadict["command"] as? String) == "clear_notification",
              let tag = liveActivityTag(in: userInfo),
              LiveActivityRegistry.hasReportedToken(forTag: tag) else { return nil }
        return tag
        #else
        return nil
        #endif
    }

    private static func isLiveActivityCommand(_ userInfo: [AnyHashable: Any]) -> Bool {
        guard let hadict = userInfo["homeassistant"] as? [String: Any] else { return false }
        return (hadict["live_update"] as? Bool) == true || (hadict["command"] as? String) == "live_activity"
    }

    private static func isCommand(_ userInfo: [AnyHashable: Any]) -> Bool {
        guard let hadict = userInfo["homeassistant"] as? [String: Any] else { return false }
        return (hadict["command"] as? String) != nil
    }
}
