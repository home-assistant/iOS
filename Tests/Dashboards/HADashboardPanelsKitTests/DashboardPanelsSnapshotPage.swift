import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// Each page the snapshot tests draw, on the fixture host, in the state it is drawn in.
///
/// The map is not among them: its tiles come from Apple's servers after the page is drawn. The
/// calendar opens on 1 June 2026, the day the history and activity pages are pointed at, with the
/// family's events in the middle of the weeks it reads; its event details are drawn on their own. The
/// energy dashboard opens on today, whose date it writes, so it is drawn before it is set up; its
/// cards are drawn on their own, over a fixed day, by `DashboardEnergyCardSnapshotTests`.
enum DashboardPanelsSnapshotPage: String, CaseIterable {
    case calendarWithoutCalendars = "calendar-without-calendars"
    case calendar
    case calendarEvent = "calendar-event"
    case todo
    case energyNotSetUp = "energy-not-set-up"
    case history
    case historyWithoutSources = "history-without-sources"
    case logbook
    case updates
    case repairs
    case repairsIssue = "repairs-issue"
    case discoveredDevices = "discovered-devices"
    case mediaBrowser = "media-browser"
    case mediaBrowserFolder = "media-browser-folder"
    case profileGeneral = "profile-general"
    case profileAppearance = "profile-appearance"
    case profileLocalization = "profile-localization"
    case profileSecurity = "profile-security"
    case system
    case systemGeneral = "system-general"
    case systemAbout = "system-about"
    case systemLogs = "system-logs"
    case systemLogEntry = "system-log-entry"
    case systemRawLog = "system-raw-log"
    case systemNetwork = "system-network"
    case systemStorage = "system-storage"
    case systemHardware = "system-hardware"
    case systemBackups = "system-backups"
    case systemBackup = "system-backup"
    case systemAnalytics = "system-analytics"
    case configSummary = "config-summary"
    case voiceAssistants = "voice-assistants"
    case voicePipeline = "voice-pipeline"
    case voiceExposedEntities = "voice-exposed-entities"
    case dashboards
    case energyConfiguration = "energy-configuration"
    case tools
    case toolsStates = "tools-states"
    case toolsState = "tools-state"
    case toolsTemplate = "tools-template"
    case toolsEvents = "tools-events"
    case toolsActions = "tools-actions"
    case toolsStatistics = "tools-statistics"
    case toolsYAML = "tools-yaml"
    case toolsAssist = "tools-assist"

    /// The page on a host of its own, as the app would show it.
    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = DashboardPanelsPreviewHost()
        switch self {
        case .calendarWithoutCalendars:
            DashboardCalendarPage(
                host: DashboardPanelsPreviewHost(context: DashboardPreviewFixtures.context),
                title: "Calendar"
            ) { Self.barItems } menuItems: { Self.menuItems }
        case .calendar:
            DashboardCalendarPage(
                host: host,
                title: "Calendar",
                today: DashboardPanelsPreviewFixtures.morning.start
            ) { Self.barItems } menuItems: { Self.menuItems }
        case .calendarEvent:
            Self.calendarEventDetail
                .environmentObject(host.context)
        case .todo:
            DashboardTodoPage(
                host: host,
                address: DashboardPanelsPreviewFixtures.todoAddress,
                title: "To-do lists"
            ) { Self.barItems } menuItems: { Self.menuItems }
        case .energyNotSetUp:
            DashboardEnergyPage(host: Self.withoutEnergy(host), title: "Energy") {
                Self.barItems
            } menuItems: {
                Self.menuItems
            }
        case .history:
            DashboardHistoryPage(
                host: host,
                address: DashboardPanelsPreviewFixtures.historyAddress,
                title: "History"
            ) { Self.barItems } menuItems: { Self.menuItems }
        case .historyWithoutSources:
            DashboardHistoryPage(
                host: host,
                address: "/history?start_date=2026-06-01T08:00:00.000Z&end_date=2026-06-01T14:00:00.000Z",
                title: "History"
            ) {
                Self.barItems
            } menuItems: {
                Self.menuItems
            }
        case .mediaBrowser:
            DashboardMediaBrowserPage(host: host, address: "/media-browser/browser", title: "Media") {
                Self.barItems
            } menuItems: {
                Self.menuItems
            }
        case .profileGeneral, .profileAppearance, .profileLocalization, .profileSecurity:
            DashboardProfilePage(host: host, address: profileAddress, title: "Profile") {
                Self.barItems
            } menuItems: {
                Self.menuItems
            }
        case .mediaBrowserFolder:
            NavigationStack {
                DashboardMediaFolderView(
                    host: host,
                    player: .thisDevice,
                    item: DashboardMediaPreviewLibrary.albums.children[0],
                    rootTitle: "Media",
                    onOpen: { _ in },
                    onPlay: { _ in }
                )
            }
            .environmentObject(host.context)
        case .logbook:
            DashboardLogbookPage(
                host: host,
                address: DashboardPanelsPreviewFixtures.logbookAddress,
                title: "Activity"
            ) { Self.barItems } menuItems: { Self.menuItems }
        case .updates:
            NavigationStack {
                DashboardUpdatesPage(host: host)
            }
            .environmentObject(host.context)
        case .repairs:
            NavigationStack {
                DashboardRepairsPage(host: host)
            }
            .environmentObject(host.context)
        case .repairsIssue:
            NavigationStack {
                DashboardRepairsIssueView(
                    issue: DashboardPanelsPreviewFixtures.repairs.issues[1],
                    page: DashboardPanelsPreviewFixtures.repairs,
                    onSetIgnored: { _ in nil },
                    onRepair: {}
                )
            }
            .environmentObject(host.context)
        case .discoveredDevices:
            NavigationStack {
                DashboardDiscoveredDevicesPage(host: host)
            }
            .environmentObject(host.context)
        default:
            systemPage(host: host)
                .environmentObject(host.context)
                .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
        }
    }

    /// The system's pages, the dashboards' and voice assistants' settings and the developer
    /// tools, at the fixtures' noon.
    @MainActor
    @ViewBuilder
    private func systemPage(host: DashboardPanelsPreviewHost) -> some View {
        NavigationStack {
            switch self {
            case .system:
                DashboardSystemPage(host: host)
            case .systemGeneral:
                DashboardGeneralPage(host: host)
            case .systemAbout:
                DashboardAboutPage(host: host, appVersion: "2026.12 (1)")
            case .systemLogs:
                DashboardLogsPage(host: host)
            case .systemLogEntry:
                DashboardLogEntryView(entry: Self.logEntry)
            case .systemRawLog:
                DashboardRawLogView(host: host)
            case .systemNetwork:
                DashboardNetworkPage(host: host)
            case .systemStorage:
                DashboardStoragePage(host: host)
            case .systemHardware:
                DashboardHardwarePage(host: host)
            case .systemBackups:
                DashboardBackupsPage(host: host)
            case .systemBackup:
                DashboardBackupDetailView(backup: Self.backup)
            case .systemAnalytics:
                DashboardAnalyticsPage(host: host)
            case .configSummary:
                List {
                    DashboardConfigSummarySections(host: host)
                }
                .navigationTitle("Settings")
            case .voiceAssistants:
                DashboardVoiceAssistantsPage(host: host)
            case .voicePipeline:
                DashboardAssistPipelineView(
                    pipeline: AssistPipelineSummary(
                        id: "local",
                        name: "Local",
                        language: "nl",
                        conversationEngine: "homeassistant",
                        speechToTextEngine: "stt.faster_whisper",
                        textToSpeechEngine: "tts.piper",
                        textToSpeechVoice: "nl_NL-mls-medium",
                        wakeWordEntity: "wake_word.openwakeword"
                    ),
                    isPreferred: false
                )
            case .voiceExposedEntities:
                DashboardExposedEntitiesPage(
                    assistant: .assist,
                    entityIds: ["light.ceiling", "light.floor_lamp", "cover.blinds"]
                )
            case .dashboards:
                DashboardDashboardsPage(host: host)
            case .energyConfiguration:
                DashboardEnergyConfigurationPage(host: host)
            case .tools:
                DashboardToolsPage(host: host)
            case .toolsStates:
                DashboardStatesToolPage(host: host)
            case .toolsState:
                DashboardStateDetailView(entityId: "light.ceiling")
            case .toolsTemplate:
                DashboardTemplateToolPage(
                    host: Self.rendering(host),
                    template: "The temperature is {{ 25 }} °C.\n\n"
                        + "The sun rose {{ relative_time(states.sun.sun.last_changed) }} ago."
                )
            case .toolsEvents:
                DashboardEventsToolPage(host: host, subscribeTo: "state_changed", isListening: true)
            case .toolsActions:
                DashboardActionsToolPage(
                    host: host,
                    call: ServerActionCall(value: [
                        "action": "light.turn_on", "target": ["entity_id": "light.ceiling"],
                        "data": ["brightness_pct": 47],
                    ]),
                    isYAML: true
                )
            case .toolsStatistics:
                DashboardStatisticsToolPage(host: host)
            case .toolsYAML:
                DashboardYAMLToolPage(host: host)
            case .toolsAssist:
                DashboardAssistToolPage(
                    host: host,
                    sentences: "Turn on the ceiling light\nMake me a sandwich",
                    parses: true
                )
            default:
                EmptyView()
            }
        }
    }

    /// The fixtures' automatic backup, kept here and in the cloud.
    private static var backup: BackupSummary {
        BackupSummary(
            id: "a1b2c3",
            name: "Automatic backup 2026.12.1",
            date: DashboardSystemPreviewServer.now.addingTimeInterval(-6 * 3600),
            locations: [
                BackupLocation(agentId: "backup.local", size: 412_000_000, isProtected: true),
                BackupLocation(agentId: "cloud.cloud", size: 412_000_000, isProtected: false),
            ],
            isAutomatic: true,
            homeAssistantVersion: "2026.12.1",
            apps: ["Mosquitto broker"],
            folders: ["media", "share"]
        )
    }

    /// A host whose templates render to the demo template's first line.
    @MainActor
    private static func rendering(_ host: DashboardPanelsPreviewHost) -> DashboardPanelsPreviewHost {
        host.context.renderTemplate = { _ in
            AsyncStream { continuation in
                continuation.yield(.rendered("The temperature is 25 °C.\n\nThe sun rose 6 hours ago.", type: .string))
                continuation.finish()
            }
        }
        return host
    }

    /// The fixtures' entry of a custom integration.
    private static var logEntry: SystemLogEntry {
        SystemLogEntry(
            name: "homeassistant.components.hue.light",
            messages: ["Unable to reach bridge 192.0.2.30", "Bridge 192.0.2.30 timed out"],
            level: .error,
            source: ("components/hue/light.py", 112),
            exception: "TimeoutError: timed out",
            count: 4,
            timestamp: DashboardSystemPreviewServer.now.addingTimeInterval(-600),
            firstOccurred: DashboardSystemPreviewServer.now.addingTimeInterval(-3 * 3600)
        )
    }

    /// The address of the profile's page.
    private var profileAddress: String {
        switch self {
        case .profileAppearance: "/profile/preferences"
        case .profileLocalization: "/profile/localization"
        case .profileSecurity: "/profile/security"
        default: "/profile"
        }
    }

    /// How much of the page is drawn: a phone's screen, or all of a long settings page.
    var size: CGSize {
        switch self {
        case .profileGeneral: CGSize(width: PanelSnapshotRenderer.phone.width, height: 1000)
        case .profileSecurity: CGSize(width: PanelSnapshotRenderer.phone.width, height: 1600)
        case .systemAbout, .systemStorage, .toolsActions, .toolsTemplate, .toolsEvents:
            CGSize(width: PanelSnapshotRenderer.phone.width, height: 1200)
        default: PanelSnapshotRenderer.phone
        }
    }

    /// What the host puts in the bar beside a page's own items.
    @ToolbarContentBuilder
    private static var barItems: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    }

    @ToolbarContentBuilder
    private static var menuItems: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .ellipsis)
        }
    }

    @MainActor
    private static func withoutEnergy(_ host: DashboardPanelsPreviewHost) -> DashboardPanelsPreviewHost {
        host.energyPreferences = EnergyDashboardPreferences()
        return host
    }

    /// A weekly event of the family calendar, on 1 June 2026.
    @MainActor
    private static var calendarEventDetail: some View {
        let start = DashboardPanelsPreviewFixtures.morning.start.addingTimeInterval(3600)
        return DashboardCalendarEventDetail(
            event: CalendarEvent(
                entityId: "calendar.family",
                uid: "swim",
                summary: "Swimming lesson",
                start: start,
                end: start.addingTimeInterval(3600),
                rrule: "FREQ=WEEKLY",
                description: "Bring the **goggles**.",
                location: "Sports centre"
            ),
            source: CalendarSource(entityId: "calendar.family", name: "Family", colorIndex: 1, features: 7),
            color: .blue,
            time: "09:00 – 10:00",
            onEdit: {}
        )
    }
}
