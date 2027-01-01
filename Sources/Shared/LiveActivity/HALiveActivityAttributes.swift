#if os(iOS) && !targetEnvironment(macCatalyst)
import ActivityKit
import SwiftUI

/// ActivityAttributes for Home Assistant Live Activities.
///
/// Field names intentionally mirror the Android companion app's notification fields
/// so that automations can target both platforms with minimal differences.
///
/// ⚠️ NEVER rename this struct or its fields post-ship.
/// The `attributes-type` string in APNs push-to-start payloads must exactly match
/// the Swift struct name (case-sensitive). Renaming breaks all in-flight activities.
@available(iOS 17.2, macOS 14.2, *)
public struct HALiveActivityAttributes: ActivityAttributes {
    // MARK: - Static Attributes (set once at creation, cannot change)

    /// Identifies the Live Activity, so later notifications update it instead of starting another.
    ///
    /// Required. Use letters, numbers, hyphens and underscores, up to 64 characters. Every
    /// notification with the same tag updates the same Live Activity, and `clear_notification`
    /// with that tag ends it. Same meaning as Android's `tag`.
    ///
    /// Payload key: `data.data.tag`.
    ///
    /// ```yaml
    /// action: notify.mobile_app_<your_device>
    /// data:
    ///   message: "Rinsing"
    ///   title: "Washing Machine"
    ///   data:
    ///     tag: washing-machine
    ///     live_update: true
    /// ```
    public let tag: String

    /// The heading shown when the Live Activity starts.
    ///
    /// Set at the top level of the action's data, next to `message`. An update refreshes the
    /// heading through ``ContentState/title``. Defaults to ``defaultTitle`` when empty.
    ///
    /// Payload key: `data.title`.
    ///
    /// ```yaml
    /// action: notify.mobile_app_<your_device>
    /// data:
    ///   title: "Front Door"
    ///   message: "Unlocked by Alex"
    ///   data:
    ///     tag: front-door
    ///     live_update: true
    /// ```
    public let title: String

    public static var defaultTitle: String { L10n.LiveActivity.defaultTitle }

    /// Webhook id of the Home Assistant server that started this activity, so a tap can open
    /// the originating server when several are configured. Optional: nil for activities created
    /// before this shipped, or when the start path doesn't supply it.
    public let serverWebhookId: String?

    /// Server send-time of the push-to-start, in Unix epoch seconds, stamped by the push relay.
    /// When Core re-sends a start before it has a per-activity token, two activities can exist for
    /// one tag; the registry keeps the one with the largest `startedAt` and dismisses the rest, so
    /// duplicates collapse to the newest deterministically (ActivityKit exposes no creation order).
    /// Optional: nil for activities started before this shipped, which then sort oldest.
    public let startedAt: TimeInterval?

    /// Static-attribute coding keys. `serverWebhookId` maps to the snake_case `webhook_id` key
    /// carried in the APNs push-to-start `attributes`. Adding optional fields is safe; renaming
    /// or removing breaks in-flight activities.
    enum CodingKeys: String, CodingKey {
        case tag
        case title
        case serverWebhookId = "webhook_id"
        case startedAt = "started_at"
    }

    // MARK: - Dynamic State

    /// Codable state that can be updated via push or local update.
    /// Field names map to Android companion app notification data fields.
    public struct ContentState: Codable, Hashable {
        /// The heading shown above the message.
        ///
        /// Mirrors the top-level `title` so an update can change the heading. Empty or missing
        /// keeps the heading the activity started with.
        ///
        /// Payload key: `data.title`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Dryer"
        ///   message: "Cooling down"
        ///   data:
        ///     tag: laundry
        ///     live_update: true
        /// ```
        public var title: String?

        /// The main text of the Live Activity.
        ///
        /// Set at the top level of the action's data. Each update replaces it, so send the
        /// current status every time.
        ///
        /// Payload key: `data.message`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Package Delivery"
        ///   message: "Out for delivery, arriving by 5 PM"
        ///   data:
        ///     tag: package
        ///     live_update: true
        /// ```
        public var message: String

        /// A short status shown in the compact Dynamic Island.
        ///
        /// Use it for a percentage, a stage name or a short value. Keep it to about 10
        /// characters so it fits next to the camera.
        ///
        /// Payload key: `data.data.critical_text`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "EV Charging"
        ///   message: "Charging at 11 kW"
        ///   data:
        ///     tag: ev-charging
        ///     live_update: true
        ///     critical_text: "62%"
        /// ```
        public var criticalText: String?

        /// The current progress value.
        ///
        /// Drawn as a bar together with ``progressMax``. JSON decimals are rounded to the nearest
        /// whole number, because a strict integer decode would drop the whole update.
        ///
        /// Payload key: `data.data.progress`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Backup"
        ///   message: "Copying files"
        ///   data:
        ///     tag: backup
        ///     live_update: true
        ///     progress: 45
        ///     progress_max: 100
        /// ```
        public var progress: Int?

        /// The value at which the progress bar is full.
        ///
        /// A progress bar appears only when both ``progress`` and `progress_max` are set. The bar
        /// shows `progress` divided by `progress_max`.
        ///
        /// Payload key: `data.data.progress_max`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "3D Printer"
        ///   message: "Layer 120 of 480"
        ///   data:
        ///     tag: printer
        ///     live_update: true
        ///     progress: 120
        ///     progress_max: 480
        /// ```
        public var progressMax: Int?

        /// Shows a live timer instead of static text.
        ///
        /// Requires `when`. The timer counts down while ``countdownEnd`` is in the future, and
        /// counts up from it once it has passed. With ``chronometerStart`` set it counts up from
        /// that anchor toward `countdownEnd` and stops there. It ticks on its own, so updates are
        /// only needed when something else changes.
        ///
        /// Payload key: `data.data.chronometer`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Oven Timer"
        ///   message: "Pizza in the oven"
        ///   data:
        ///     tag: oven-timer
        ///     live_update: true
        ///     chronometer: true
        ///     when: 2700
        ///     when_relative: true
        /// ```
        public var chronometer: Bool?

        /// The moment the timer counts toward or from.
        ///
        /// Built from `when` and `when_relative`. With `when_relative: true`, `when` is seconds
        /// from the moment the notification arrives; otherwise it is a Unix timestamp. A future
        /// time counts down to it with a bar that drains. A past time counts up from it with no
        /// bar, so `when: -600` with `when_relative: true` shows a timer that started 10 minutes
        /// ago, as Android does. Resending the same relative `when` restarts the timer, so use a
        /// timestamp to keep a timer running across updates.
        ///
        /// Payload keys: `data.data.when` and `data.data.when_relative`. Content-state key:
        /// `countdown_end` (Unix epoch seconds).
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Garage Door"
        ///   message: "Open"
        ///   data:
        ///     tag: garage-door
        ///     live_update: true
        ///     chronometer: true
        ///     when: -600
        ///     when_relative: true
        /// ```
        public var countdownEnd: Date?

        /// Start anchor for a count-up that stops at ``countdownEnd``.
        ///
        /// The timer shows the time elapsed since this date and stops on reaching `countdownEnd`.
        /// Nil for countdowns and open-ended count-ups. Notification payloads do not set it.
        ///
        /// Content-state key: `chronometer_start` (Unix epoch seconds).
        public var chronometerStart: Date?

        /// Where a countdown's progress bar starts.
        ///
        /// A Unix timestamp, usually the moment the countdown began. The bar fills or drains between
        /// this date and ``countdownEnd`` and keeps its place across updates and redraws. Send the same
        /// value with every update to keep the bar where it is, or a new one to start the bar over.
        /// When unset, or not before `countdownEnd`, the bar starts from the moment it is drawn. Only
        /// the bar uses it: the timer text still counts down. Decoded leniently, so a value that is not
        /// a number is ignored instead of failing the whole update. Older app versions ignore it.
        ///
        /// Payload key: `data.data.timer_start`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Workout"
        ///   message: "Halfway there"
        ///   data:
        ///     tag: workout
        ///     live_update: true
        ///     chronometer: true
        ///     when: 1796408400
        ///     timer_start: 1796407200
        ///     progress_bar_direction: increasing
        /// ```
        public var timerStart: Date?

        /// The icon shown next to the title.
        ///
        /// Any Material Design Icons name with the `mdi:` prefix.
        ///
        /// Payload key: `data.data.notification_icon`. Content-state key: `icon`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Washing Machine"
        ///   message: "Rinsing"
        ///   data:
        ///     tag: washing-machine
        ///     live_update: true
        ///     notification_icon: "mdi:washing-machine"
        /// ```
        public var icon: String?

        /// The color of the icon.
        ///
        /// A hex color such as `#2196F3`. It also colors the progress bar unless
        /// ``progressBarColor`` is set.
        ///
        /// Payload key: `data.data.notification_icon_color`. Content-state key: `color`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Washing Machine"
        ///   message: "Rinsing"
        ///   data:
        ///     tag: washing-machine
        ///     live_update: true
        ///     notification_icon: "mdi:washing-machine"
        ///     notification_icon_color: "#2196F3"
        /// ```
        public var color: String?

        /// What opens when the Live Activity is tapped.
        ///
        /// Resolved like a notification tap: a Home Assistant path such as `/lovelace/home` opens
        /// in the app, and a full `https://` address opens in the browser. Nil opens the server
        /// that started the activity. It applies to the notification it arrives with, so include
        /// it in every update that needs it.
        ///
        /// Payload key: `data.data.url`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Front Door"
        ///   message: "Someone is at the door"
        ///   data:
        ///     tag: front-door
        ///     live_update: true
        ///     url: "/lovelace/cameras"
        /// ```
        public var url: String?

        /// The background color on the Lock Screen.
        ///
        /// A hex color such as `#101820`. When unset, the background is transparent and the Lock
        /// Screen's own material shows through. Text picks a contrasting color unless
        /// ``textColor`` is set.
        ///
        /// Payload key: `data.data.background_color`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Security"
        ///   message: "All doors locked"
        ///   data:
        ///     tag: security
        ///     live_update: true
        ///     background_color: "#101820"
        /// ```
        public var backgroundColor: String?

        /// The text color on the Lock Screen.
        ///
        /// A hex color such as `#FFFFFF`. Overrides the color picked to contrast with
        /// ``backgroundColor`` or with the Lock Screen's own background.
        ///
        /// Payload key: `data.data.text_color`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Security"
        ///   message: "Motion in the backyard"
        ///   data:
        ///     tag: security
        ///     live_update: true
        ///     background_color: "#FFF3E0"
        ///     text_color: "#E65100"
        /// ```
        public var textColor: String?

        /// The color of the progress or timer bar.
        ///
        /// A hex color such as `#FF9800`. Falls back to ``color`` when unset.
        ///
        /// Payload key: `data.data.progress_bar_color`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Oven Timer"
        ///   message: "Pizza in the oven"
        ///   data:
        ///     tag: oven-timer
        ///     live_update: true
        ///     chronometer: true
        ///     when: 2700
        ///     when_relative: true
        ///     progress_bar_color: "#F44336"
        /// ```
        public var progressBarColor: String?

        /// Whether the bar fills up or drains.
        ///
        /// `increasing` fills the bar and `decreasing` drains it. It changes only the bar, never
        /// the numbers next to it. When unset, a progress bar fills and a countdown timer's bar
        /// drains. Stored as the raw wire string so an unrecognised value falls back to the
        /// default instead of failing the strict content-state decode, which would drop the whole
        /// update. Read it through ``resolvedProgressBarDirection``.
        ///
        /// Payload key: `data.data.progress_bar_direction`.
        ///
        /// ```yaml
        /// action: notify.mobile_app_<your_device>
        /// data:
        ///   title: "Workout"
        ///   message: "Session in progress"
        ///   data:
        ///     tag: workout
        ///     live_update: true
        ///     chronometer: true
        ///     when: 1200
        ///     when_relative: true
        ///     progress_bar_direction: increasing
        /// ```
        public var progressBarDirection: String?

        /// Recognised `progress_bar_direction` values.
        public enum ProgressBarDirection: String {
            case increasing
            case decreasing
        }

        // MARK: - Computed helpers (not sent over wire)

        /// Progress as a fraction in [0, 1] for use in SwiftUI ProgressView.
        public var progressFraction: Double? {
            guard let p = progress, let m = progressMax, m > 0 else { return nil }
            return Double(p) / Double(m)
        }

        /// Parsed `progressBarDirection` (case-insensitive). Nil when unset or unrecognised,
        /// so each bar keeps its own default: a static bar fills as progress increases, a
        /// countdown timer bar drains, and a bounded count-up timer bar fills.
        public var resolvedProgressBarDirection: ProgressBarDirection? {
            progressBarDirection.flatMap { ProgressBarDirection(rawValue: $0.lowercased()) }
        }

        /// Fraction of the static progress bar to fill, honoring `progress_bar_direction`:
        /// `decreasing` fills with what remains (`1 - progressFraction`) so the bar drains as
        /// progress advances. Percent labels intentionally keep showing `progressFraction` —
        /// the direction only flips the visual fill.
        public var progressBarFillFraction: Double? {
            guard let fraction = progressFraction else { return nil }
            return resolvedProgressBarDirection == .decreasing ? 1 - fraction : fraction
        }

        // MARK: - CodingKeys

        /// Explicit coding keys so that JSON field names match the Android notification fields.
        enum CodingKeys: String, CodingKey {
            case title
            case message
            case criticalText = "critical_text"
            case progress
            case progressMax = "progress_max"
            case chronometer
            case countdownEnd = "countdown_end"
            case chronometerStart = "chronometer_start"
            case timerStart = "timer_start"
            case icon
            case color
            case url
            case backgroundColor = "background_color"
            case textColor = "text_color"
            case progressBarColor = "progress_bar_color"
            case progressBarDirection = "progress_bar_direction"
        }

        // MARK: - Init

        public init(
            message: String,
            title: String? = nil,
            criticalText: String? = nil,
            progress: Int? = nil,
            progressMax: Int? = nil,
            chronometer: Bool? = nil,
            countdownEnd: Date? = nil,
            chronometerStart: Date? = nil,
            timerStart: Date? = nil,
            icon: String? = nil,
            color: String? = nil,
            url: String? = nil,
            backgroundColor: String? = nil,
            textColor: String? = nil,
            progressBarColor: String? = nil,
            progressBarDirection: String? = nil
        ) {
            self.title = title
            self.message = message
            self.criticalText = criticalText
            self.progress = progress
            self.progressMax = progressMax
            self.chronometer = chronometer
            self.countdownEnd = countdownEnd
            self.chronometerStart = chronometerStart
            self.timerStart = timerStart
            self.icon = icon
            self.color = color
            self.url = url
            self.backgroundColor = backgroundColor
            self.textColor = textColor
            self.progressBarColor = progressBarColor
            self.progressBarDirection = progressBarDirection
        }

        // MARK: - Codable

        // ActivityKit decodes content-state with the default JSONDecoder, which
        // treats `Date` as seconds since 2001-01-01. HA core sends Unix epoch
        // seconds, so map countdownEnd manually via timeIntervalSince1970 to
        // avoid a ~31-year offset. The encoder is symmetric for round-tripping.
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            if let decodedTitle = try container.decodeIfPresent(String.self, forKey: .title), !decodedTitle.isEmpty {
                self.title = decodedTitle
            } else {
                self.title = nil
            }
            self.message = try container.decode(String.self, forKey: .message)
            self.criticalText = try container.decodeIfPresent(String.self, forKey: .criticalText)
            self.progress = Self.decodeRoundedInt(container, forKey: .progress)
            self.progressMax = Self.decodeRoundedInt(container, forKey: .progressMax)
            self.chronometer = try container.decodeIfPresent(Bool.self, forKey: .chronometer)
            if let timestamp = try container.decodeIfPresent(Double.self, forKey: .countdownEnd) {
                self.countdownEnd = Date(timeIntervalSince1970: timestamp)
            } else {
                self.countdownEnd = nil
            }
            if let timestamp = try container.decodeIfPresent(Double.self, forKey: .chronometerStart) {
                self.chronometerStart = Date(timeIntervalSince1970: timestamp)
            } else {
                self.chronometerStart = nil
            }
            if let timestamp = try? container.decodeIfPresent(Double.self, forKey: .timerStart) {
                self.timerStart = Date(timeIntervalSince1970: timestamp)
            } else {
                self.timerStart = nil
            }
            self.icon = try container.decodeIfPresent(String.self, forKey: .icon)
            self.color = try container.decodeIfPresent(String.self, forKey: .color)
            self.url = try container.decodeIfPresent(String.self, forKey: .url)
            self.backgroundColor = try container.decodeIfPresent(String.self, forKey: .backgroundColor)
            self.textColor = try container.decodeIfPresent(String.self, forKey: .textColor)
            self.progressBarColor = try container.decodeIfPresent(String.self, forKey: .progressBarColor)
            self.progressBarDirection = try container.decodeIfPresent(String.self, forKey: .progressBarDirection)
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encodeIfPresent(title, forKey: .title)
            try container.encode(message, forKey: .message)
            try container.encodeIfPresent(criticalText, forKey: .criticalText)
            try container.encodeIfPresent(progress, forKey: .progress)
            try container.encodeIfPresent(progressMax, forKey: .progressMax)
            try container.encodeIfPresent(chronometer, forKey: .chronometer)
            if let countdownEnd {
                try container.encode(countdownEnd.timeIntervalSince1970, forKey: .countdownEnd)
            }
            if let chronometerStart {
                try container.encode(chronometerStart.timeIntervalSince1970, forKey: .chronometerStart)
            }
            if let timerStart {
                try container.encode(timerStart.timeIntervalSince1970, forKey: .timerStart)
            }
            try container.encodeIfPresent(icon, forKey: .icon)
            try container.encodeIfPresent(color, forKey: .color)
            try container.encodeIfPresent(url, forKey: .url)
            try container.encodeIfPresent(backgroundColor, forKey: .backgroundColor)
            try container.encodeIfPresent(textColor, forKey: .textColor)
            try container.encodeIfPresent(progressBarColor, forKey: .progressBarColor)
            try container.encodeIfPresent(progressBarDirection, forKey: .progressBarDirection)
        }

        // HA may send progress/progress_max as a JSON float (e.g. 20.1234). ActivityKit decodes
        // content-state OS-side with a strict JSONDecoder, so decoding those keys as Int would throw
        // and drop the whole remote update (stale activity) or reject a push-to-start. Decode as
        // Double and round so both integer and fractional values map to the nearest Int.
        private static func decodeRoundedInt(
            _ container: KeyedDecodingContainer<CodingKeys>,
            forKey key: CodingKeys
        ) -> Int? {
            guard let value = try? container.decodeIfPresent(Double.self, forKey: key) else {
                return nil
            }
            return Int(exactly: value.rounded())
        }
    }

    // MARK: - Init

    public init(tag: String, title: String, serverWebhookId: String? = nil, startedAt: TimeInterval? = nil) {
        self.tag = tag
        self.title = title
        self.serverWebhookId = serverWebhookId
        self.startedAt = startedAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.tag = try container.decode(String.self, forKey: .tag)
        if let decodedTitle = try container.decodeIfPresent(String.self, forKey: .title), !decodedTitle.isEmpty {
            self.title = decodedTitle
        } else {
            self.title = Self.defaultTitle
        }
        self.serverWebhookId = try container.decodeIfPresent(String.self, forKey: .serverWebhookId)
        self.startedAt = try container.decodeIfPresent(TimeInterval.self, forKey: .startedAt)
    }

    // MARK: - Display

    public func displayTitle(for state: ContentState) -> String {
        state.title ?? title
    }
}
#endif
