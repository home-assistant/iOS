import Foundation
import PromiseKit
import UserNotifications

public struct ServerAlert: Codable, Equatable {
    public struct VersionRequirement: Codable, Equatable {
        var min: Version?
        var max: Version?
        /// Whether the alert names a version here at all, even one this app cannot read (an Android
        /// version, say): only an alert with no versions anywhere applies to everyone.
        var hasBounds: Bool

        private enum CodingKeys: CodingKey {
            case min, max
        }

        public init(min: Version?, max: Version?) {
            self.min = min
            self.max = max
            self.hasBounds = min != nil || max != nil
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let minString = try container.decodeIfPresent(String.self, forKey: .min)
            let maxString = try container.decodeIfPresent(String.self, forKey: .max)
            self.min = minString.flatMap { try? Version(hassVersion: $0) }
            self.max = maxString.flatMap { try? Version(hassVersion: $0) }
            self.hasBounds = minString != nil || maxString != nil
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(min?.description, forKey: .min)
            try container.encode(max?.description, forKey: .max)
        }

        public func shouldTrigger(for compare: Version) -> Bool {
            if let min, let max {
                return compare >= min && compare <= max
            } else if let min {
                return compare >= min
            } else if let max {
                return compare <= max
            } else {
                // no provided min or max means it doesn't affect this version at all
                return false
            }
        }
    }

    public var id: String
    public var date: Date
    public var url: URL
    public var message: String
    public var adminOnly: Bool
    public var ios: VersionRequirement
    public var core: VersionRequirement
    public var android: VersionRequirement

    /// Whether the alert names no version for any platform, which makes it apply to everyone.
    public var appliesToAllVersions: Bool {
        !ios.hasBounds && !core.hasBounds && !android.hasBounds
    }

    /// Whether this app's version, or the Core version of one of the servers, is in the alert's range.
    public func applies(toAppVersion appVersion: Version, serverVersions: [Version]) -> Bool {
        ios.shouldTrigger(for: appVersion) || serverVersions.contains(where: core.shouldTrigger(for:))
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.date = try container.decode(Date.self, forKey: .date)
        self.url = try container.decode(URL.self, forKey: .url)
        self.message = try container.decode(String.self, forKey: .message)
        self.adminOnly = try container.decodeIfPresent(Bool.self, forKey: .adminOnly) ?? false
        self.ios = try container.decodeIfPresent(VersionRequirement.self, forKey: .ios) ?? .init(min: nil, max: nil)
        self.core = try container.decodeIfPresent(VersionRequirement.self, forKey: .core) ?? .init(min: nil, max: nil)
        self.android = try container.decodeIfPresent(VersionRequirement.self, forKey: .android)
            ?? .init(min: nil, max: nil)
    }

    init(
        id: String,
        date: Date,
        url: URL,
        message: String,
        adminOnly: Bool,
        ios: VersionRequirement,
        core: VersionRequirement,
        android: VersionRequirement = .init(min: nil, max: nil)
    ) {
        self.id = id
        self.date = date
        self.url = url
        self.message = message
        self.adminOnly = adminOnly
        self.ios = ios
        self.core = core
        self.android = android
    }

    /// An alert to see how alerts look, from Settings → Debugging. Unique each time, so showing it never
    /// counts against a real alert.
    public static func simulated(message: String) -> ServerAlert {
        ServerAlert(
            id: "simulated-\(UUID().uuidString)",
            date: Current.date(),
            url: URL(string: "https://alerts.home-assistant.io/")!,
            message: message,
            adminOnly: false,
            ios: .init(min: nil, max: nil),
            core: .init(min: nil, max: nil)
        )
    }

    public static func == (lhs: ServerAlert, rhs: ServerAlert) -> Bool {
        lhs.id == rhs.id
            && abs(lhs.date.timeIntervalSince(rhs.date)) < 1
            && lhs.url == rhs.url
            && lhs.message == rhs.message
            && lhs.adminOnly == rhs.adminOnly
            && lhs.ios == rhs.ios
            && lhs.core == rhs.core
            && lhs.android == rhs.android
    }
}

public class ServerAlerter {
    /// The `userInfo` key under which an alert's notification carries the URL a tap opens.
    public static let notificationURLKey = "server_alert_url"

    /// How many launches show an alert's banner before it stays hidden.
    static let maximumDisplayCount = 2

    /// How long a server gets to say whether the user is an administrator before it counts as "no". At
    /// launch that includes connecting and signing in, which a busy device can take well over 10 seconds
    /// to do, and only an admin-only alert waits for it.
    static let userTimeout: TimeInterval = 30

    /// How long to keep learning the network while no server can be asked, and how long to wait between
    /// attempts. Non-private for tests.
    static var networkRetryTimeout: TimeInterval = userTimeout
    static var networkRetryInterval: TimeInterval = 1

    /// The launch argument the end-to-end tests pass their own feed in with (`-E2E_ALERTS_URL <url>`).
    static let e2eFeedURLKey = "E2E_ALERTS_URL"

    private var apiUrl: URL {
        Self.feedURL(defaults: Current.settingsStore.prefs, configuration: Current.appConfiguration)
    }

    /// The published feed, or in the end-to-end tests' configuration the one they hand the app, so a
    /// run never depends on what alerts.home-assistant.io happens to publish that day.
    static func feedURL(defaults: UserDefaults, configuration: AppConfiguration) -> URL {
        if configuration == .fastlaneSnapshot,
           let override = defaults.string(forKey: e2eFeedURLKey).flatMap(URL.init(string:)) {
            return override
        }
        return URL(string: "https://alerts.home-assistant.io/mobile.json")!
    }

    private let addRequest: (UNNotificationRequest, @escaping (Error?) -> Void) -> Void

    public init(
        addRequest: @escaping (UNNotificationRequest, @escaping (Error?) -> Void) -> Void = {
            Current.userNotificationCenter.add($0, withCompletionHandler: $1)
        }
    ) {
        self.addRequest = addRequest
    }

    enum AlerterError: LocalizedError {
        case privacyDisabled

        var errorDescription: String? {
            switch self {
            case .privacyDisabled:
                return "<privacy disabled>"
            }
        }
    }

    public func check(dueToUserInteraction: Bool) -> Promise<ServerAlert> {
        guard Current.settingsStore.privacy.alerts || dueToUserInteraction else {
            return .init(error: AlerterError.privacyDisabled)
        }

        return firstly {
            URLSession.shared.dataTask(.promise, with: apiUrl).map(\.data)
        }.map { [self] data -> [ServerAlert] in
            try decode(data).filter(isApplicable(_:))
        }.then { [self] alerts -> Promise<[ServerAlert]> in
            // Only an admin-only alert needs the servers asked, which can take up to `userTimeout`.
            guard alerts.contains(where: \.adminOnly) else { return .value(alerts) }
            return isAdminOnAnyServerPromise().map { [self] isAdmin in
                // Asked again: while the servers answered, one may have updated its Core or been removed.
                alerts.filter { (!$0.adminOnly || isAdmin) && isApplicable($0) }
            }
        }.firstValue
    }

    private func isApplicable(_ alert: ServerAlert) -> Bool {
        !isHandled(alert: alert) && alert.applies(
            toAppVersion: Current.clientVersion(),
            serverVersions: Current.servers.all.map(\.info.version)
        )
    }

    /// Every published alert, newest first, whether or not it applies to this device. Admin-only
    /// alerts are left out unless the user is an administrator on one of their servers.
    public func allAlerts() async throws -> [ServerAlert] {
        let (data, _) = try await URLSession.shared.data(from: apiUrl)
        let alerts = try decode(data)
        let isAdmin = alerts.contains(where: \.adminOnly) ? await isAdminOnAnyServer() : false
        return alerts.filter { !$0.adminOnly || isAdmin }.sorted { $0.date > $1.date }
    }

    private func isAdminOnAnyServerPromise() -> Promise<Bool> {
        Promise { seal in
            Task { await seal.fulfill(isAdminOnAnyServer()) }
        }
    }

    /// Asks every server at once, so one that is offline costs at most `userTimeout`.
    private func isAdminOnAnyServer() async -> Bool {
        let users = await reachableAPIs().map { $0.connection.caches.user.once().promise }
        return await withTaskGroup(of: Bool.self) { group in
            for user in users {
                group.addTask { await (try? Promise(user).asyncValue(timeout: Self.userTimeout))?.isAdmin == true }
            }
            for await isAdmin in group where isAdmin {
                group.cancelAll()
                return true
            }
            return false
        }
    }

    /// At launch the network information is not loaded yet, and a server reached through its internal
    /// URL has no API until it is: without it, admin-only alerts never showed. A busy launch can also
    /// outlast the refresh, which then keeps what was known before, nothing on a cold launch, so while
    /// no server can be asked it is tried again for as long as a server gets to answer.
    private func reachableAPIs() async -> [HomeAssistantAPI] {
        let deadline = Date().addingTimeInterval(Self.networkRetryTimeout)
        await Current.connectivity.refreshNetworkInformation()
        var apis = Current.apis
        while apis.isEmpty, !Current.servers.all.isEmpty, Date() < deadline {
            // Throws once the task is cancelled, e.g. by leaving the Alerts screen, which ends the retries.
            guard await (try? Task.sleep(for: .seconds(Self.networkRetryInterval))) != nil else { break }
            await Current.connectivity.refreshNetworkInformation()
            apis = Current.apis
        }
        return apis
    }

    private func decode(_ data: Data) throws -> [ServerAlert] {
        // allows individual alerts to fail to parse, in case e.g. somebody typos something
        struct FailableServerAlert: Decodable {
            var alert: ServerAlert?
            init(from decoder: Decoder) throws {
                self.alert = try? ServerAlert(from: decoder)
            }
        }
        return try with(JSONDecoder()) {
            $0.dateDecodingStrategy = .iso8601
            $0.keyDecodingStrategy = .convertFromSnakeCase
        }
        .decode([FailableServerAlert].self, from: data)
        .compactMap(\.alert)
    }

    private var allShownKeys: String { "ServerAlerterViewedAlerts" }
    private var allNotifiedKeys: String { "ServerAlerterNotifiedAlerts" }

    /// Records that the alert's banner was shown, so it stops showing after `maximumDisplayCount`
    /// launches, and posts it as a local notification the first time.
    public func markShown(alert: ServerAlert) {
        var shown = Current.settingsStore.prefs.stringArray(forKey: allShownKeys) ?? []
        shown.append(alert.id)
        Current.settingsStore.prefs.set(shown, forKey: allShownKeys)
        notifyIfNeeded(alert: alert)
    }

    private func isHandled(alert: ServerAlert) -> Bool {
        let shown = Current.settingsStore.prefs.stringArray(forKey: allShownKeys) ?? []
        return shown.filter { $0 == alert.id }.count >= Self.maximumDisplayCount
    }

    /// Posts the alert as a local notification, once per alert however often it is shown. An alert
    /// whose notification could not be scheduled is tried again the next time it is shown.
    private func notifyIfNeeded(alert: ServerAlert) {
        let prefs = Current.settingsStore.prefs
        let notifiedKey = allNotifiedKeys
        guard prefs.stringArray(forKey: notifiedKey)?.contains(alert.id) != true else { return }

        let content = UNMutableNotificationContent()
        content.body = Self.notificationBody(for: alert, servers: Current.servers.all)
        // The in-app toast is the active signal: the notification waits quietly on the Lock Screen and in
        // Notification Center, without a sound or lighting up the screen.
        content.interruptionLevel = .passive
        content.userInfo = [Self.notificationURLKey: alert.url.absoluteString]
        let request = UNNotificationRequest(identifier: "server-alert-\(alert.id)", content: content, trigger: nil)
        addRequest(request) { error in
            if let error {
                Current.Log.error("failed to post alert notification: \(error)")
                return
            }
            prefs.set((prefs.stringArray(forKey: notifiedKey) ?? []) + [alert.id], forKey: notifiedKey)
        }
    }

    /// The alert's message, led by the names of the servers it covers when the app has more than one, so
    /// the notification says which server needs updating: "(Home) Update Home Assistant Core…".
    static func notificationBody(for alert: ServerAlert, servers: [Server]) -> String {
        guard servers.count > 1 else { return alert.message }
        let affected = servers.filter { alert.core.shouldTrigger(for: $0.info.version) }.map(\.info.name)
        guard !affected.isEmpty else { return alert.message }
        return L10n.Alerts.ServerAlert.bodyWithServers(
            ListFormatter.localizedString(byJoining: affected),
            alert.message
        )
    }

    /// The URL a tap on an alert's notification opens, or nil for any other notification.
    public static func notificationURL(from content: UNNotificationContent) -> URL? {
        (content.userInfo[notificationURLKey] as? String).flatMap(URL.init(string:))
    }
}
