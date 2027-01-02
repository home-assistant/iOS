import SFSafeSymbols
import Shared
import SwiftUI

enum SettingsItem: String, Hashable, CaseIterable {
    case servers
    case general
    case gestures
    case greetings
    case kiosk
    case location
    case remindersSync
    case voiceToolsServer
    case notifications
    case liveActivities
    case sensors
    case nfc
    case macToolbar
    case widgets
    case appIconShortcuts
    case siri
    case watch
    case carPlay
    case appleTV
    case help
    case permissions
    case privacy
    case debugging
    case alerts
    case appLabs
    case whatsNew
    case transferToNewApp

    var title: String {
        switch self {
        case .servers: return L10n.Settings.ConnectionSection.servers
        case .general: return L10n.SettingsDetails.General.title
        case .macToolbar: return L10n.Settings.MacToolbar.title
        case .gestures: return L10n.Gestures.Screen.title
        case .greetings: return L10n.Settings.Greetings.title
        case .kiosk: return L10n.Kiosk.title
        case .location: return L10n.Settings.DetailsSection.LocationSettingsRow.title
        case .remindersSync: return L10n.Settings.RemindersSync.title
        case .voiceToolsServer: return L10n.Settings.VoiceToolsServer.title
        case .notifications: return L10n.Settings.DetailsSection.NotificationSettingsRow.title
        case .liveActivities: return L10n.LiveActivity.title
        case .sensors: return L10n.SettingsSensors.title
        case .nfc: return L10n.Tags.title
        case .widgets: return L10n.Settings.Widgets.title
        case .appIconShortcuts: return L10n.Settings.AppIconShortcuts.title
        case .siri: return L10n.Settings.Siri.title
        case .watch: return L10n.Settings.DetailsSection.AppleWatchRow.title
        case .carPlay: return L10n.Settings.DetailsSection.CarPlayRow.title
        case .appleTV: return L10n.Settings.AppleTv.title
        case .help: return L10n.helpLabel
        case .permissions: return L10n.SettingsSensors.Permissions.header
        case .privacy: return L10n.SettingsDetails.Privacy.title
        case .debugging: return L10n.Settings.Debugging.title
        case .alerts: return L10n.Settings.Alerts.title
        case .appLabs: return L10n.Settings.AppLabs.title
        case .whatsNew: return L10n.Settings.WhatsNew.title
        case .transferToNewApp: return L10n.Settings.TransferToNewApp.title
        }
    }

    /// Identifies the entry's row for UI tests.
    var accessibilityIdentifier: String {
        self == .alerts ? AccessibilityIdentifier.settingsAlerts.rawValue : "settings.item.\(rawValue)"
    }

    /// Explanatory text shown under the title in the settings list, for entries whose
    /// title alone does not convey what they are.
    var subtitle: String? {
        switch self {
        case .appLabs: return L10n.Settings.AppLabs.SettingsRow.subtitle
        default: return nil
        }
    }

    static let iconSize: CGFloat = 24

    var materialIcon: MaterialDesignIcons {
        switch self {
        case .servers: return .serverIcon
        case .general: return .paletteOutlineIcon
        case .macToolbar: return .dockWindowIcon
        case .gestures: return .gestureIcon
        case .greetings: return .airplaneIcon
        case .kiosk: return .tabletDashboardIcon
        case .location: return .crosshairsGpsIcon
        case .remindersSync: return .formatListChecksIcon
        case .voiceToolsServer: return .accountVoiceIcon
        case .notifications: return .bellOutlineIcon
        case .liveActivities: return .playBoxOutlineIcon
        case .sensors: return .formatListBulletedIcon
        case .nfc: return .nfcVariantIcon
        case .widgets: return .widgetsIcon
        case .appIconShortcuts: return .applicationIcon
        case .siri: return .microphoneMessageIcon
        case .watch: return .watchVariantIcon
        case .carPlay: return .carBackIcon
        case .appleTV: return .televisionIcon
        case .help: return .helpCircleOutlineIcon
        case .permissions: return .shieldKeyOutlineIcon
        case .privacy: return .lockOutlineIcon
        case .debugging: return .bugIcon
        case .alerts: return .alertOutlineIcon
        case .appLabs: return .flaskOutlineIcon
        case .whatsNew: return .starIcon
        case .transferToNewApp: return .cellphoneArrowDownIcon
        }
    }

    var icon: some View {
        icon(size: Self.iconSize)
    }

    @ViewBuilder
    func icon(size: CGFloat) -> some View {
        if self == .siri, #available(iOS 26.0, macOS 26.0, *) {
            Image(systemSymbol: SFSymbol(rawValue: "siri"))
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        } else {
            MaterialDesignIconsImage(icon: materialIcon, size: size)
        }
    }

    var accessoryIcon: some View {
        Group {
            if self == .help || self == .whatsNew {
                MaterialDesignIconsImage(icon: .openInNewIcon, size: 18)
                    .foregroundColor(.secondary)
            }
        }
    }

    @ViewBuilder
    var destinationView: some View {
        switch self {
        case .servers:
            SettingsServersView()
        case .general:
            GeneralSettingsView()
        case .macToolbar:
            MacToolbarSettingsView()
        case .gestures:
            #if os(macOS)
            EmptyView()
            #else
            GesturesSetupView()
            #endif
        case .greetings:
            GreetingsSettingsView()
        case .kiosk:
            KioskSettingsView()
        case .location:
            LocationSettingsView()
        case .remindersSync:
            RemindersSyncSettingsView()
        case .voiceToolsServer:
            VoiceToolsServerSettingsView()
        case .notifications:
            SettingsNotificationsView()
        case .liveActivities:
            #if os(iOS) && !targetEnvironment(macCatalyst)
            if #available(iOS 17.2, macOS 14.2, *) {
                LiveActivitySettingsView()
            }
            #else
            EmptyView()
            #endif
        case .sensors:
            SensorListView()
        case .nfc:
            TagsView()
        case .widgets:
            CustomWidgetsListView()
        case .appIconShortcuts:
            AppIconShortcutsConfigurationView()
        case .siri:
            SiriSettingsView()
        case .watch:
            WatchConfigurationView()
        case .carPlay:
            CarPlayConfigurationView()
        case .appleTV:
            AppleTVSettingsView()
        case .help:
            EmptyView()
        case .permissions:
            SensorPermissionsView()
        case .privacy:
            PrivacyView()
        case .debugging:
            DebugView()
        case .alerts:
            ServerAlertsView()
        case .appLabs:
            AppLabsView()
        case .whatsNew, .transferToNewApp:
            EmptyView()
        }
    }

    var isVisible: Bool {
        // Filter based on platform
        #if targetEnvironment(macCatalyst) || os(macOS)
        let hiddenItems: [SettingsItem] = [
            .servers,
            .gestures,
            .watch,
            .carPlay,
            .appIconShortcuts,
            .appleTV,
            .nfc,
            .help,
            .whatsNew,
            // Sandboxed Catalyst builds lack the calendars entitlement EventKit needs.
            .remindersSync,
        ]

        if hiddenItems.contains(self) {
            return false
        }
        #endif

        switch self {
        case .liveActivities:
            return Self.canShowLiveActivities
        case .macToolbar:
            // Managing toolbar entities only makes sense on macOS, where the toolbar exists.
            return Current.isMac
        case .watch:
            return Self.isWatchAvailable
        case .carPlay:
            return Self.isPhone
        case .appleTV:
            // The Apple TV app is only on TestFlight while it matures.
            return Current.isTestFlight
        case .appLabs:
            // App Labs is limited to TestFlight builds while its features mature.
            return AppLabsFeature.isLabsAvailable
        default:
            return true
        }
    }

    /// Localized synonyms used by the settings search index, in addition to the item title.
    var searchKeywords: [String] {
        guard let keywords = localizedSearchKeywords else { return [] }
        return keywords
            .components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    private var localizedSearchKeywords: String? {
        switch self {
        case .servers: return L10n.Settings.SearchKeywords.servers
        case .general: return L10n.Settings.SearchKeywords.general
        case .macToolbar: return L10n.Settings.SearchKeywords.macToolbar
        case .gestures: return L10n.Settings.SearchKeywords.gestures
        case .greetings: return L10n.Settings.SearchKeywords.greetings
        case .kiosk: return L10n.Settings.SearchKeywords.kiosk
        case .location: return L10n.Settings.SearchKeywords.location
        case .remindersSync: return L10n.Settings.SearchKeywords.remindersSync
        case .voiceToolsServer: return L10n.Settings.SearchKeywords.voiceToolsServer
        case .notifications: return L10n.Settings.SearchKeywords.notifications
        case .liveActivities: return L10n.Settings.SearchKeywords.liveActivities
        case .sensors: return L10n.Settings.SearchKeywords.sensors
        case .nfc: return L10n.Settings.SearchKeywords.nfc
        case .widgets: return L10n.Settings.SearchKeywords.widgets
        case .appIconShortcuts: return L10n.Settings.SearchKeywords.appIconShortcuts
        case .siri: return L10n.Settings.SearchKeywords.siri
        case .watch:
            // The complications are a page inside the watch's, so what finds them leads there.
            return [
                L10n.Settings.SearchKeywords.watch,
                L10n.Settings.DetailsSection.WatchRowComplications.title,
                L10n.Settings.SearchKeywords.complications,
            ].joined(separator: ",")
        case .carPlay: return L10n.Settings.SearchKeywords.carPlay
        case .appleTV: return L10n.Settings.SearchKeywords.appleTv
        case .help: return L10n.Settings.SearchKeywords.help
        case .permissions: return L10n.Settings.SearchKeywords.permissions
        case .privacy: return L10n.Settings.SearchKeywords.privacy
        case .debugging: return L10n.Settings.SearchKeywords.debugging
        case .alerts: return L10n.Settings.SearchKeywords.alerts
        case .appLabs: return L10n.Settings.SearchKeywords.appLabs
        case .whatsNew, .transferToNewApp: return nil
        }
    }

    /// Searchable rows provided by the destination screen, so screen content is
    /// indexed by the root settings search.
    var contentSearchEntries: [SettingsSearchEntry] {
        switch self {
        case .servers: return SettingsServersView.settingsSearchEntries
        case .general: return GeneralSettingsView.settingsSearchEntries
        case .macToolbar: return MacToolbarSettingsView.settingsSearchEntries
        case .gestures:
            #if os(macOS)
            return []
            #else
            return GesturesSetupView.settingsSearchEntries
            #endif
        case .greetings: return GreetingsSettingsView.settingsSearchEntries
        case .kiosk: return KioskSettingsView.settingsSearchEntries
        case .location: return LocationSettingsView.settingsSearchEntries
        case .remindersSync: return RemindersSyncSettingsView.settingsSearchEntries
        case .voiceToolsServer: return VoiceToolsServerSettingsView.settingsSearchEntries
        case .notifications: return NotificationSettingsView.settingsSearchEntries
        case .liveActivities:
            #if os(iOS) && !targetEnvironment(macCatalyst)
            if #available(iOS 17.2, macOS 14.2, *) {
                return LiveActivitySettingsView.settingsSearchEntries
            }
            return []
            #else
            return []
            #endif
        case .sensors: return SensorListView.settingsSearchEntries
        case .nfc: return TagsView.settingsSearchEntries
        case .widgets: return CustomWidgetsListView.settingsSearchEntries
        case .appIconShortcuts: return AppIconShortcutsConfigurationView.settingsSearchEntries
        case .siri: return SiriSettingsView.settingsSearchEntries
        case .watch: return WatchConfigurationView.settingsSearchEntries
        case .carPlay: return CarPlayConfigurationView.settingsSearchEntries
        case .appleTV: return AppleTVSettingsView.settingsSearchEntries
        case .permissions: return SensorPermissionsView.settingsSearchEntries
        case .privacy: return PrivacyView.settingsSearchEntries
        case .debugging: return DebugView.settingsSearchEntries
        case .alerts: return ServerAlertsView.settingsSearchEntries
        case .appLabs: return AppLabsView.settingsSearchEntries
        case .help, .whatsNew, .transferToNewApp: return []
        }
    }

    /// The destination screen rows matching the given query, surfaced as the
    /// subtitle of this item in search results.
    func contentMatches(searchQuery: String) -> [SettingsSearchEntry] {
        let query = searchQuery.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return [] }
        return contentSearchEntries.filter { $0.matches(searchQuery: query) }
    }

    /// A short listing of matched screen rows, shown as the row subtitle in
    /// search results, or nil when the query matches no screen content.
    func contentMatchesSubtitle(searchQuery: String) -> String? {
        let matched = contentMatches(searchQuery: searchQuery)
        guard !matched.isEmpty else { return nil }
        return matched.prefix(3).map(\.title).joined(separator: ", ")
    }

    func matches(searchQuery: String) -> Bool {
        let query = searchQuery.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return true }
        if title.localizedStandardContains(query) {
            return true
        }
        if searchKeywords.contains(where: { $0.localizedStandardContains(query) }) {
            return true
        }
        return !contentMatches(searchQuery: query).isEmpty
    }

    /// Whether this is an iPhone, the only device an Apple Watch pairs with or CarPlay runs from.
    private static var isPhone: Bool {
        #if os(macOS)
        false
        #else
        UIDevice.current.userInterfaceIdiom == .phone
        #endif
    }

    private static var isWatchAvailable: Bool {
        guard isPhone else { return false }
        if Current.isDebug {
            return true
        } else if case .paired = Communicator.shared.lastKnownWatchState {
            // The cached state, not `currentWatchState`: `isVisible` runs on the main thread for
            // every settings list evaluation, and the live getters synchronously wait on WCSession's
            // internal operation queue, which can stall while the session is busy.
            return true
        }
        return false
    }

    private static var canShowLiveActivities: Bool {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 17.2, macOS 14.2, *) {
            return true
        } else {
            return false
        }
        #else
        return false
        #endif
    }
}

// MARK: - Wrapper Views for UIKit Controllers

struct SettingsNotificationsView: View {
    var body: some View {
        NotificationSettingsView()
    }
}
