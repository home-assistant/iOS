#if os(iOS) && !targetEnvironment(macCatalyst)
import ActivityKit
import Foundation
import PromiseKit
import SharedPush

// MARK: - HandlerStartOrUpdateLiveActivity

/// Starts or updates a Live Activity from a Home Assistant notification.
///
/// A notification becomes a Live Activity when its nested data sets `live_update: true`, the
/// same key Android uses for Live Updates, so one automation can serve both platforms. The
/// legacy `message: live_activity` command is handled the same way. A notification whose
/// ``HALiveActivityAttributes/tag`` matches a running activity updates it instead of starting
/// another.
///
/// `title` and `message` sit at the top level of the action's data; every other key sits in the
/// nested `data`. Each key is documented on the property it fills: see
/// ``HALiveActivityAttributes`` and ``HALiveActivityAttributes/ContentState``. Keys the handler
/// reads itself:
///
/// - `live_update`: set to `true` to start or update a Live Activity. Without it the
///   notification is delivered as a regular notification.
/// - `silent`: set to `true` to deliver an update without a sound, at a lower, power-saving
///   priority that iOS may delay or group. It has no effect on the notification that starts the
///   activity.
/// - `relevance_score`: see ``relevanceScore(from:)``.
///
/// ```yaml
/// action: notify.mobile_app_<your_device>
/// data:
///   title: "Washing Machine"
///   message: "Spinning"
///   data:
///     tag: washing-machine
///     live_update: true
///     silent: true
/// ```
///
/// To end the Live Activity, send `clear_notification` as the message with the same tag:
///
/// ```yaml
/// action: notify.mobile_app_<your_device>
/// data:
///   message: clear_notification
///   data:
///     tag: washing-machine
/// ```
@available(iOS 17.2, macOS 14.2, *)
struct HandlerStartOrUpdateLiveActivity: NotificationCommandHandler {
    private enum ValidationError: Error {
        case missingTag
        case invalidTag
    }

    func handle(_ payload: [String: Any]) -> Promise<Void> {
        Promise { seal in
            Task {
                do {
                    let request = try Self.makeRequest(from: payload)

                    // Record the disclosure on both start paths. settingsStore is App-Group-backed,
                    // so the extension's write is visible to the app's Settings screen — without this
                    // a Live Activity started via the extension hand-off (drained straight through the
                    // registry, bypassing this handler) would never set the flag.
                    Self.showPrivacyDisclosureIfNeeded()

                    // PushProvider (NEAppPushProvider) runs in a separate OS process — ActivityKit is
                    // unavailable there, and (unlike APNs) a notification delivered over the local-push
                    // channel is never re-delivered to the main app. So instead of dropping the request,
                    // hand it off to the app via the App Group queue + a Darwin signal, mirroring
                    // HandlerClearNotification's end hand-off. The app drains it on the signal and at
                    // launch/foreground, and reports back through the confirm id carried in the request
                    // so the extension can have the server re-send via APNs when the app can't show it.
                    if Current.isAppExtension {
                        Current.Log.verbose(
                            "HandlerStartOrUpdateLiveActivity: handing off start for tag \(request.tag) to the app"
                        )
                        LiveActivityPendingStart.append(request)
                        LiveActivityPendingStart.postDarwinSignal()
                        seal.fulfill(())
                        return
                    }

                    // In-app path handles APNs (foreground willPresent already plays the sound and
                    // suppresses the banner; background shows the system banner). Alerting is owned
                    // there, so the ActivityKit alert is only used on the local-push drain path.
                    _ = try await Current.liveActivityRegistry?.startOrUpdate(
                        tag: request.tag,
                        title: request.title,
                        serverWebhookId: request.serverWebhookId,
                        state: request.state,
                        relevanceScore: request.relevanceScore,
                        alert: false
                    )
                    seal.fulfill(())
                } catch {
                    Current.Log.error("HandlerStartOrUpdateLiveActivity: \(error)")
                    // Fulfill rather than reject for known validation/auth errors so HA
                    // doesn't treat them as transient failures and retry indefinitely.
                    switch error {
                    case ValidationError.missingTag, ValidationError.invalidTag:
                        seal.fulfill(())
                    default:
                        seal.reject(error)
                    }
                }
            }
        }
    }

    /// Validate and parse a notification payload into a serializable start/update request,
    /// shared by the in-app and extension-handoff paths.
    static func makeRequest(from payload: [String: Any]) throws -> LiveActivityPendingStart.Request {
        guard let tag = payload["tag"] as? String, !tag.isEmpty else {
            throw ValidationError.missingTag
        }
        guard isValidTag(tag) else {
            Current.Log.error(
                "HandlerStartOrUpdateLiveActivity: invalid tag '\(tag)' — must be [a-zA-Z0-9_-], max 64 chars"
            )
            throw ValidationError.invalidTag
        }
        let rawTitle = payload["title"] as? String ?? ""
        let title = rawTitle.isEmpty ? HALiveActivityAttributes.defaultTitle : rawTitle
        return LiveActivityPendingStart.Request(
            tag: tag,
            title: title,
            serverWebhookId: payload["webhook_id"] as? String,
            state: contentState(from: payload),
            relevanceScore: relevanceScore(from: payload),
            confirmID: payload[LocalPushManager.confirmIDUserInfoKey] as? String,
            alert: (payload["silent"] as? Bool) != true
        )
    }

    /// Decides which Live Activity is shown first.
    ///
    /// A number from 0.0 to 1.0. When several Live Activities are running, the highest score gets
    /// the Dynamic Island and the top of the Lock Screen. Values outside the range are clamped,
    /// numeric strings are accepted, and anything else is ignored. An update without a score keeps
    /// the current one, and an activity without one starts at 0.5.
    ///
    /// Payload key: `data.data.relevance_score`.
    ///
    /// ```yaml
    /// action: notify.mobile_app_<your_device>
    /// data:
    ///   title: "Security Alarm"
    ///   message: "Arming in 60 seconds"
    ///   data:
    ///     tag: alarm
    ///     live_update: true
    ///     relevance_score: 1.0
    /// ```
    static func relevanceScore(from payload: [String: Any]) -> Double? {
        let raw: Double?
        switch payload["relevance_score"] {
        case let number as NSNumber:
            guard CFGetTypeID(number) != CFBooleanGetTypeID() else { return nil }
            raw = number.doubleValue
        case let string as String:
            raw = Double(string.trimmingCharacters(in: .whitespaces))
        default:
            raw = nil
        }
        guard let raw, raw.isFinite else { return nil }
        return min(max(raw, 0), 1)
    }

    // MARK: - Privacy Disclosure

    /// Records that the user has started a Live Activity so that the Settings screen
    /// can surface the privacy notice on their next visit.
    /// The permanent disclosure lives in LiveActivitySettingsView's privacy section —
    /// a local notification would silently fail if notification permission is not granted.
    private static func showPrivacyDisclosureIfNeeded() {
        guard !Current.settingsStore.hasSeenLiveActivityDisclosure else { return }
        Current.settingsStore.hasSeenLiveActivityDisclosure = true
    }

    // MARK: - Validation

    /// Validates that a Live Activity tag contains only safe characters.
    ///
    /// Tags are used as ActivityKit push token topic identifiers and as keys in
    /// the activity registry dictionary. Restricting to `[a-zA-Z0-9_-]` (max 64
    /// characters) ensures they are safe for APNs payloads, UserDefaults keys,
    /// and log output without escaping or truncation issues.
    static func isValidTag(_ tag: String) -> Bool {
        guard tag.count <= 64 else { return false }
        let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_")
        return tag.unicodeScalars.allSatisfy { allowed.contains($0) }
    }

    // MARK: - Payload Parsing

    static func contentState(from payload: [String: Any]) -> HALiveActivityAttributes.ContentState {
        let title = (payload["title"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        let message = payload["message"] as? String ?? ""
        let criticalText = payload["critical_text"] as? String
        // Round so both Int and Double JSON values (e.g. 50 vs 50.9) map to the nearest Int, matching
        // the OS-side content-state decoder in HALiveActivityAttributes.ContentState.
        let progress = (payload["progress"] as? NSNumber).flatMap { Int(exactly: $0.doubleValue.rounded()) }
        let progressMax = (payload["progress_max"] as? NSNumber).flatMap { Int(exactly: $0.doubleValue.rounded()) }
        let chronometer = payload["chronometer"] as? Bool
        let icon = payload[NotificationPayloadKey.notificationIcon.rawValue] as? String
        let color = payload[NotificationPayloadKey.notificationIconColor.rawValue] as? String
        let url = payload["url"] as? String
        let backgroundColor = payload["background_color"] as? String
        let textColor = payload["text_color"] as? String
        let progressBarColor = payload["progress_bar_color"] as? String
        let progressBarDirection = payload["progress_bar_direction"] as? String

        // `when` + `when_relative` → absolute timer end date.
        // Parsed as Double to preserve sub-second Unix timestamps sent by HA.
        var countdownEnd: Date?
        if let when = (payload["when"] as? NSNumber).map(\.doubleValue) {
            let whenRelative = payload["when_relative"] as? Bool ?? false
            countdownEnd = whenRelative ? Date().addingTimeInterval(when) : Date(timeIntervalSince1970: when)
        }
        let timerStart = (payload["timer_start"] as? NSNumber).map { Date(timeIntervalSince1970: $0.doubleValue) }

        return HALiveActivityAttributes.ContentState(
            message: message,
            title: title,
            criticalText: criticalText,
            progress: progress,
            progressMax: progressMax,
            chronometer: chronometer,
            countdownEnd: countdownEnd,
            timerStart: timerStart,
            icon: icon,
            color: color,
            url: url,
            backgroundColor: backgroundColor,
            textColor: textColor,
            progressBarColor: progressBarColor,
            progressBarDirection: progressBarDirection
        )
    }
}

#endif
