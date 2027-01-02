import Foundation
import KeychainAccess
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

/// Contains shared constants
public enum AppConstants {
    /// Product name of the Nabu Casa remote access service. Not localized.
    public static let homeAssistantLinkName = "Home Assistant Link"

    public enum WebURLs {
        public static var homeAssistant = URL(string: "https://www.home-assistant.io")!
        public static var homeAssistantGetStarted = URL(string: "https://www.home-assistant.io/installation/")!
        public static var homeAssistantCompanionGetStarted =
            URL(string: "https://companion.home-assistant.io/docs/getting_started/")!
        public static var companionAppDocs = URL(string: "https://companion.home-assistant.io")!
        public static var companionAppDocsTroubleshooting =
            URL(string: "https://companion.home-assistant.io/docs/troubleshooting/errors")!
        public static var appTransferTroubleshooting =
            URL(
                string: "https://companion.home-assistant.io/docs/troubleshooting/ios-developer-account-migration#the-new-app-could-not-receive-the-transfer"
            )!
        public static var beta = URL(string: "https://companion.home-assistant.io/app/ios/beta")!
        public static var betaMac = URL(string: "https://companion.home-assistant.io/app/ios/beta_mac")!
        public static var review = URL(string: "https://companion.home-assistant.io/app/ios/review")!
        public static var reviewMac = URL(string: "https://companion.home-assistant.io/app/ios/review_mac")!
        public static var translate = URL(string: "https://companion.home-assistant.io/app/ios/translate")!
        public static var forums = URL(string: "https://community.home-assistant.io/")!
        public static var chat = URL(string: "https://companion.home-assistant.io/app/ios/chat")!
        public static var twitter = URL(string: "https://twitter.com/home_assistant")!
        public static var facebook = URL(string: "https://www.facebook.com/292963007723872")!
        public static var repo = URL(string: "https://companion.home-assistant.io/app/ios/repo")!
        public static var issues = URL(string: "https://companion.home-assistant.io/app/ios/issues")!
        public static var companionAppConnectionSecurityLevel =
            URL(string: "https://companion.home-assistant.io/docs/getting_started/connection-security-level")!
        public static var companionLocalPush =
            URL(string: "https://companion.home-assistant.io/app/ios/local-push")!
        public static var nfcDocs =
            URL(string: "https://companion.home-assistant.io/app/ios/nfc")!
        public static var liveActivitiesDocs =
            URL(string: "https://companion.home-assistant.io/docs/notifications/live-activities")!
        public static var appleDropSupportiOS15 =
            URL(string: "https://ohf.to/ha/apple-drop-support")!
    }

    /// Paths on a Home Assistant server.
    public enum ServerPaths {
        /// The icon of an app the Supervisor runs.
        public static func appIcon(slug: String) -> String {
            "/api/hassio/addons/\(slug)/icon"
        }
    }

    public enum QueryItems: String, CaseIterable {
        case openMoreInfoDialog = "more-info-entity-id"
        case isComingFromAppIntent = "isComingFromAppIntent"
    }

    public enum WebRTC {
        public static let iceServers = [
            "stun:stun.home-assistant.io:80",
            "stun:stun.home-assistant.io:3478",
        ]
    }

    public enum Firebase {
        public static let pushURLString = "https://mobile-apps.home-assistant.io/api/sendPushNotification"
    }

    /// Home Assistant Blue
    public static var tintColor: UIColor {
        #if os(watchOS)
        return lighterTintColor
        #else
        return .dynamic(light: darkerTintColor, dark: lighterTintColor)
        #endif
    }

    public static var lighterTintColor: UIColor {
        UIColor(hue: 199.0 / 360.0, saturation: 0.99, brightness: 0.96, alpha: 1.0)
    }

    public static var darkerTintColor: UIColor {
        UIColor(hue: 199.0 / 360.0, saturation: 0.99, brightness: 0.67, alpha: 1.0)
    }

    /// Help icon UIBarButtonItem
    #if os(iOS)
    public static var helpBarButtonItem: UIBarButtonItem {
        with(UIBarButtonItem(
            icon: .helpCircleOutlineIcon,
            target: nil,
            action: nil
        )) {
            $0.accessibilityLabel = L10n.helpLabel
        }
    }
    #endif

    /// The Bundle ID used for the AppGroupID
    public static var BundleID: String {
        let baseBundleID = Bundle.main.bundleIdentifier!
        var removeBundleSuffix = baseBundleID.replacingOccurrences(of: ".APNSAttachmentService", with: "")
        removeBundleSuffix = removeBundleSuffix.replacingOccurrences(of: ".Intents", with: "")
        removeBundleSuffix = removeBundleSuffix.replacingOccurrences(of: ".NotificationContentExtension", with: "")
        removeBundleSuffix = removeBundleSuffix.replacingOccurrences(of: ".TodayWidget", with: "")
        removeBundleSuffix = removeBundleSuffix.replacingOccurrences(of: ".watchkitapp.watchkitextension", with: "")
        removeBundleSuffix = removeBundleSuffix.replacingOccurrences(of: ".watchkitapp", with: "")
        removeBundleSuffix = removeBundleSuffix.replacingOccurrences(of: ".Widgets", with: "")
        removeBundleSuffix = removeBundleSuffix.replacingOccurrences(of: ".ShareExtension", with: "")
        removeBundleSuffix = removeBundleSuffix.replacingOccurrences(of: ".PushProvider", with: "")
        removeBundleSuffix = removeBundleSuffix.replacingOccurrences(of: ".Matter", with: "")

        return removeBundleSuffix
    }

    public static func backgroundTaskIdentifier(suffix: String) -> String {
        let permitted = Bundle.main.object(forInfoDictionaryKey: "BGTaskSchedulerPermittedIdentifiers") as? [String]
        return permitted?.first { $0.hasSuffix(".\(suffix)") } ?? "\(BundleID).\(suffix)"
    }

    /// The scheme the build answers to, which is its own (`ENV_URL_HANDLER`) whatever configuration it
    /// runs in: a debug build running the end-to-end tests as the release client is still only opened
    /// by the system for the scheme it registered.
    public static var deeplinkURL: URL {
        URL(string: Current.isDebug ? "homeassistant-dev://" : "homeassistant://")!
    }

    /// Every scheme the app answers to — the release one and the debug build's. A URL carrying one
    /// of these is handled inside the app; anything else lives somewhere on the web.
    public static let deeplinkSchemes: Set<String> = ["homeassistant", "homeassistant-dev"]

    /// Roots a scheme-less, slash-less navigation path (`map/0` → `/map/0`) so an HA path that is
    /// missing its leading slash still resolves in the frontend. Anything already rooted, or that
    /// carries a scheme — `https://`, `mailto:`, or the app's own `homeassistant://` deep links —
    /// is returned unchanged, so external URLs open in the browser and deep links are handled by
    /// the URL handler as deep links rather than being coerced into a path.
    public static func normalizedNavigationDestination(_ raw: String) -> String {
        guard !raw.hasPrefix("/"), URL(string: raw)?.scheme == nil else { return raw }
        return "/" + raw
    }

    public static func invitationURL(serverURL: URL) -> URL? {
        guard let encodedURLString = serverURL.absoluteString
            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            return nil
        }
        return URL(string: "https://my.home-assistant.io/invite/#url=\(encodedURLString)")
    }

    public static func navigateDeeplinkURL(
        path: String,
        serverId: String,
        queryParams: String? = nil,
        avoidUnnecessaryReload: Bool
    ) -> URL? {
        var url = URL(
            string: "\(AppConstants.deeplinkURL.absoluteString)navigate/\(path)?server=\(serverId)&avoidUnnecessaryReload=\(avoidUnnecessaryReload)&\(AppConstants.QueryItems.isComingFromAppIntent.rawValue)=true"
        )

        if let queryParams, let newURL = URL(string: "\(url?.absoluteString ?? "")&\(queryParams)") {
            url = newURL
        }

        return url
    }

    public static func openPageDeeplinkURL(path: String, serverId: String) -> URL? {
        AppConstants.navigateDeeplinkURL(path: path, serverId: serverId, avoidUnnecessaryReload: true)?
            .withWidgetAuthenticity()
    }

    /// Where tapping an area lands: the area's own view on the dashboard that has one, which is
    /// what the frontend opens when an area is tapped.
    ///
    /// `dashboardPath` is the dashboard that owns those views — see
    /// `AppPanel.areasDashboardPath(serverId:)`; the view under it is `areas-<area_id>`, the path
    /// `computeAreaPath` builds in home-assistant/frontend. A server that has no such dashboard
    /// passes `nil`, and the area opens on its Settings page instead of nowhere.
    public static func openAreaDeeplinkURL(areaId: String, serverId: String, dashboardPath: String?) -> URL? {
        guard !areaId.isEmpty else { return nil }
        let path: String = {
            guard let dashboardPath, !dashboardPath.isEmpty else {
                return "config/areas/area/\(areaId)"
            }
            return "\(dashboardPath)/areas-\(areaId)"
        }()
        return AppConstants.navigateDeeplinkURL(
            path: path,
            serverId: serverId,
            avoidUnnecessaryReload: true
        )?.withWidgetAuthenticity()
    }

    public static func openEntityDeeplinkURL(entityId: String, serverId: String) -> URL? {
        AppConstants.navigateDeeplinkURL(
            path: "",
            serverId: serverId,
            queryParams: "\(AppConstants.QueryItems.openMoreInfoDialog.rawValue)=\(entityId)",
            avoidUnnecessaryReload: true
        )?.withWidgetAuthenticity()
    }

    public static func openEntityMoreInfoDeeplinkURL(entityId: String) -> URL? {
        var components = URLComponents(string: "\(AppConstants.deeplinkURL.absoluteString)navigate/")
        components?.queryItems = [
            URLQueryItem(name: AppConstants.QueryItems.openMoreInfoDialog.rawValue, value: entityId),
        ]
        return components?.url
    }

    public static func openEntityMoreInfoDeeplinkURL(entityId: String, serverName: String) -> URL? {
        guard let base = openEntityMoreInfoDeeplinkURL(entityId: entityId),
              var components = URLComponents(url: base, resolvingAgainstBaseURL: false) else {
            return nil
        }
        components.queryItems = (components.queryItems ?? []) + [URLQueryItem(name: "server", value: serverName)]
        return components.url
    }

    public static func pageDeeplinkURL(path: String) -> URL? {
        URL(string: "\(AppConstants.deeplinkURL.absoluteString)navigate/\(path)")
    }

    public static func pageDeeplinkURL(path: String, serverName: String) -> URL? {
        pageDeeplinkURL(path: path)?.appending(queryItems: [URLQueryItem(name: "server", value: serverName)])
    }

    /// Everything that survives unescaped in the `url` value of an NFC tag link: the unreserved set
    /// from RFC 3986, so the deep link's own separators cannot be mistaken for the outer URL's.
    private static let nfcTagURLAllowed = CharacterSet(
        charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
    )

    /// The URL an NFC tag carries so that scanning it opens `deeplink` in the app.
    ///
    /// iPhone background tag reading only routes the `https` universal links the app has claimed, so a
    /// bare `homeassistant://` URL written to a tag is ignored on a scan. A deep link travels on a tag
    /// wrapped in the app's documented NFC universal link instead, which `TagManager.handle(userActivity:)`
    /// unwraps back into the deep link when the scan reaches the app.
    public static func nfcTagURL(deeplink: URL) -> URL? {
        guard let encoded = deeplink.absoluteString
            .addingPercentEncoding(withAllowedCharacters: nfcTagURLAllowed) else {
            return nil
        }
        return URL(string: "https://www.home-assistant.io/ios/nfc/?url=\(encoded)")
    }

    /// Where tapping an entity lands: the frontend's more-info dialog, cameras included.
    public static func openEntityDestinationURL(entityId: String, serverId: String) -> URL? {
        openEntityDeeplinkURL(entityId: entityId, serverId: serverId)
    }

    /// Where opening an entity from the Control Center controls, Spotlight or Siri lands: the native
    /// camera player for a camera, the frontend's more-info dialog for everything else.
    ///
    /// Widgets and app icon shortcuts keep opening cameras in the more-info dialog through
    /// `openEntityDestinationURL`.
    public static func openEntityOrCameraDestinationURL(entityId: String, serverId: String) -> URL? {
        if Domain(entityId: entityId) == .camera {
            return openCameraDeeplinkURL(entityId: entityId, serverId: serverId)
        }
        return openEntityDestinationURL(entityId: entityId, serverId: serverId)
    }

    /// The deep link host that opens the native camera player.
    public static let cameraDeeplinkHost = "camera"

    public static func openCameraDeeplinkURL(entityId: String, serverId: String) -> URL? {
        var components = URLComponents(string: "\(AppConstants.deeplinkURL.absoluteString)\(cameraDeeplinkHost)/")
        components?.queryItems = [
            URLQueryItem(name: "entityId", value: entityId),
            URLQueryItem(name: "serverId", value: serverId),
        ]
        return components?.url
    }

    public static func todoListAddItemURL(listId: String, serverId: String) -> URL? {
        guard !serverId.isEmpty, !listId.isEmpty else {
            return nil
        }
        return URL(string: "\(AppConstants.deeplinkURL.absoluteString)navigate/todo")?.appending(queryItems: [
            URLQueryItem(name: "entity_id", value: listId),
            URLQueryItem(name: "serverId", value: serverId),
            URLQueryItem(name: "add_item", value: "true"),
        ])
    }

    public static func todoListOpenURL(listId: String, serverId: String) -> URL? {
        guard !serverId.isEmpty, !listId.isEmpty else {
            return nil
        }
        return URL(string: "\(AppConstants.deeplinkURL.absoluteString)navigate/todo")?.appending(queryItems: [
            URLQueryItem(name: "entity_id", value: listId),
            URLQueryItem(name: "serverId", value: serverId),
        ])
    }

    /// Opens the frontend's calendar panel, which is where a tap on the calendar widget lands.
    ///
    /// `entityId` names the calendar the tapped event belongs to, the same way the to-do deep link
    /// names a list; leaving it out opens the panel on everything, which is what a tap anywhere
    /// other than an event should do. The server is always carried, because the widget can merge
    /// calendars from several servers.
    public static func calendarOpenURL(serverId: String, entityId: String? = nil) -> URL? {
        guard !serverId.isEmpty else {
            return nil
        }
        var queryItems = [URLQueryItem(name: "serverId", value: serverId)]
        if let entityId, !entityId.isEmpty {
            queryItems.insert(URLQueryItem(name: "entity_id", value: entityId), at: 0)
        }
        return URL(string: "\(AppConstants.deeplinkURL.absoluteString)navigate/calendar")?
            .appending(queryItems: queryItems)
    }

    public static func assistDeeplinkURL(serverId: String, pipelineId: String, startListening: Bool) -> URL? {
        URL(
            string: "\(AppConstants.deeplinkURL.absoluteString)assist?serverId=\(serverId)&pipelineId=\(pipelineId)&startListening=\(startListening)"
        )?.withWidgetAuthenticity()
    }

    public static var createCustomWidgetURL: URL {
        URL(string: "\(AppConstants.deeplinkURL.absoluteString)createCustomWidget")!
    }

    /// The App Group ID used by the app and extensions for sharing data.
    public static var AppGroupID: String {
        "group." + BundleID.lowercased()
    }

    public static var AppGroupContainer: URL {
        let fileManager = FileManager.default

        let groupDir = fileManager.containerURL(forSecurityApplicationGroupIdentifier: AppConstants.AppGroupID)

        guard let groupDir else {
            Current.Log.error("Unable to get app group container URL; falling back to temporary directory")
            return URL(fileURLWithPath: NSTemporaryDirectory())
        }

        return groupDir
    }

    public static var appGRDBFile: URL {
        let fileManager = FileManager.default
        let directoryURL = Self.AppGroupContainer.appendingPathComponent("databases", isDirectory: true)
        if !fileManager.fileExists(atPath: directoryURL.path) {
            do {
                try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            } catch {
                Current.Log.error("Failed to create App GRDB file")
            }
        }
        let databaseURL = directoryURL.appendingPathComponent("App.sqlite")
        return databaseURL
    }

    public static var clientEventsFile: URL {
        let fileManager = FileManager.default
        let directoryURL = Self.AppGroupContainer.appendingPathComponent("databases", isDirectory: true)
        if !fileManager.fileExists(atPath: directoryURL.path) {
            do {
                try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            } catch {
                Current.Log.error("Failed to create Client Events file")
            }
        }
        let eventsURL = directoryURL.appendingPathComponent("clientEvents.json")
        return eventsURL
    }

    public static var notificationHistoryFile: URL {
        let fileManager = FileManager.default
        let directoryURL = Self.AppGroupContainer.appendingPathComponent("databases", isDirectory: true)
        if !fileManager.fileExists(atPath: directoryURL.path) {
            do {
                try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            } catch {
                Current.Log.error("Failed to create Notification History file")
            }
        }
        let historyURL = directoryURL.appendingPathComponent("notificationHistory.json")
        return historyURL
    }

    public static var widgetsCacheURL: URL = {
        let fileManager = FileManager.default
        let directoryURL = Self.AppGroupContainer.appendingPathComponent("caches/widgets", isDirectory: true)
        return directoryURL
    }()

    public static func widgetCachedStates(widgetId: String) -> URL {
        let fileManager = FileManager.default
        let directoryURL = Self.widgetsCacheURL
        if !fileManager.fileExists(atPath: directoryURL.path) {
            do {
                try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            } catch {
                Current.Log.error("Failed to create Client Events file")
            }
        }
        let eventsURL = directoryURL.appendingPathComponent("/widgetId-\(widgetId).json")
        return eventsURL
    }

    public static var watchMagicItemsInfo: URL {
        let fileManager = FileManager.default
        let directoryURL = Self.AppGroupContainer.appendingPathComponent("caches", isDirectory: true)
        if !fileManager.fileExists(atPath: directoryURL.path) {
            do {
                try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            } catch {
                Current.Log.error("Failed to magic items info file")
            }
        }
        let eventsURL = directoryURL.appendingPathComponent("magicItemsInfo.json")
        return eventsURL
    }

    public static var LogsDirectory: URL {
        let fileManager = FileManager.default
        let directoryURL = AppGroupContainer.appendingPathComponent("logs", isDirectory: true)

        if !fileManager.fileExists(atPath: directoryURL.path) {
            do {
                try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true, attributes: nil)
            } catch {
                fatalError("Error while attempting to create data store URL: \(error)")
            }
        }

        return directoryURL
    }

    public static var DownloadsDirectory: URL {
        var directoryURL: URL = FileManager.default.urls(for: .cachesDirectory, in: .allDomainsMask).first!

        // Save directly in macOS Downloads folder if running on Catalyst and allowed access to download folder when
        // prompted.
        if Current.isMac, let macDownloadFolder = FileManager.default.urls(
            for: .downloadsDirectory,
            in: .userDomainMask
        ).first {
            directoryURL = macDownloadFolder
        } else {
            directoryURL = directoryURL.appendingPathComponent(
                "Downloads",
                isDirectory: true
            )
        }
        if !FileManager.default.fileExists(atPath: directoryURL.path) {
            do {
                try FileManager.default.createDirectory(
                    at: directoryURL,
                    withIntermediateDirectories: true,
                    attributes: nil
                )
            } catch {
                fatalError("Error while attempting to create downloads path URL: \(error)")
            }
        }

        return directoryURL
    }

    #if os(macOS)
    public typealias AppKeychain = MacKeychain
    #else
    public typealias AppKeychain = KeychainAccess.Keychain
    #endif

    #if os(macOS)
    /// The keychain the app shares with its extensions.
    public static var Keychain: MacKeychain {
        MacKeychain(service: BundleID)
    }
    #else
    /// An initialized Keychain from KeychainAccess.
    public static var Keychain: KeychainAccess.Keychain {
        KeychainAccess.Keychain(service: BundleID)
    }
    #endif

    /// A permanent ID stored in UserDefaults and Keychain.
    public static var PermanentID: String {
        let storageKey = "deviceUID"
        let defaultsStore = UserDefaults(suiteName: AppConstants.AppGroupID)
        let keychain = AppKeychain(service: storageKey)

        if let keychainUID = keychain[storageKey] {
            return keychainUID
        }

        if let userDefaultsUID = defaultsStore?.object(forKey: storageKey) as? String {
            return userDefaultsUID
        }

        let newID = UUID().uuidString

        if keychain[storageKey] == nil {
            keychain[storageKey] = newID
        }

        if defaultsStore?.object(forKey: storageKey) == nil {
            defaultsStore?.setValue(newID, forKey: storageKey)
        }

        return newID
    }

    public static var build: String {
        SharedPlistFiles.Info.cfBundleVersion
    }

    public static var version: String {
        SharedPlistFiles.Info.cfBundleShortVersionString
    }

    static var clientVersion: Version {
        // swiftlint:disable:next force_try
        var clientVersion = try! Version(version)
        clientVersion.build = build
        return clientVersion
    }
}

public extension Version {
    static let canSendDeviceID: Version = .init(minor: 104)
    static let pedometerIconsAvailable: Version = .init(minor: 105)
    static let tagWebhookAvailable: Version = .init(minor: 114, prerelease: "b5")
    static let localPushConfirm: Version = .init(major: 2021, minor: 10, prerelease: "any0")
    static let externalBusCommandRestart: Version = .init(major: 2021, minor: 12, prerelease: "b6")
    static let updateLocationGPSOptional: Version = .init(major: 2022, minor: 2, prerelease: "any0")
    static let conversationWebhook: Version = .init(major: 2023, minor: 2, prerelease: "any0")
    /// Core's `register_sensor` accepts `null` for device class, unit, state class and entity category from 2023.2.
    static let registerSensorAcceptsNullMetadata: Version = .init(major: 2023, minor: 2, prerelease: "any0")
    static let externalBusCommandSidebar: Version = .init(major: 2023, minor: 4, prerelease: "b3")
    /// render_template accepts `report_errors`, so template errors arrive as subscription events
    /// instead of being logged only server-side.
    static let canReportTemplateErrors: Version = .init(major: 2023, minor: 9)
    static let externalBusCommandAutomationEditor: Version = .init(major: 2024, minor: 2, prerelease: "any0")
    static let canUseAppThemeForStatusBar: Version = .init(major: 2024, minor: 7)
    /// The version where the app can subscribe to entities changes with a filter (e.g. only state changes from sensor
    /// domain)
    static let canSubscribeEntitiesChangesWithFilter: Version = .init(major: 2024, minor: 10)
    /// Allows app to ask frontend to navigate to a specific page
    static let canNavigateThroughFrontend: Version = .init(major: 2025, minor: 6, prerelease: "any0")
    /// Allows app to ask frontend to navigate to a more info dialog
    static let canNavigateMoreInfoDialogThroughFrontend: Version = .init(major: 2026, minor: 1, prerelease: "any0")
    /// Frontend introduces the quickbar with Ctrl+K keyboard shortcut in 2026.2
    static let quickSearchKeyboardShortcut: Version = .init(major: 2026, minor: 2, prerelease: "any0")
    /// `frontend/get_icons` supports the `entity_component` category, letting the app resolve entity
    /// icons from the same backend data the frontend uses, from 2024.2.
    static let frontendGetIconsEntityComponent: Version = .init(major: 2024, minor: 2, prerelease: "any0")
    /// Core accepts `in_zones` in update_location payloads from 2026.6.0.
    static let inZonesOnLocationUpdate: Version = .init(major: 2026, minor: 6, patch: 0, prerelease: "any0")
    /// Frontend sends `frontend/loaded` when its launch screen is removed from 2026.8.0.
    static let frontendLoadedExternalBus: Version = .init(major: 2026, minor: 8, patch: 0, prerelease: "any0")
    /// Frontend handles safe-area insets itself from 2026.8.0, so the app can display edge-to-edge by default.
    static let canDisplayEdgeToEdge: Version = .init(major: 2026, minor: 8, patch: 0, prerelease: "any0")
    /// Core's `usage_prediction/common_control` accepts a `limit` from 2026.10.0, and rejects it before.
    static let usagePredictionCommonControlLimit: Version = .init(major: 2026, minor: 10, patch: 0, prerelease: "any0")
    /// Core accepts `raw_gps` and `raw_gps_accuracy` in update_location payloads from 2026.12.0, and rejects
    /// the whole update before, so exact-mode updates only carry them from then on.
    static let rawLocationOnLocationUpdate: Version = .init(major: 2026, minor: 12, patch: 0, prerelease: "any0")

    var coreRequiredString: String {
        L10n.requiresVersion(String(format: "core-%d.%d", major, minor ?? -1))
    }
}
