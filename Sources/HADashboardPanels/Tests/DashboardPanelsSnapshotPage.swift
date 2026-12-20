import Foundation
@testable import HADashboardPanels
import HADashboardUI
import SFSafeSymbols
import SwiftUI

/// Each page the snapshot tests draw, on the fixture host, in the state it is drawn in.
///
/// The map is not among them: its tiles come from Apple's servers after the page is drawn. The
/// calendar is drawn without calendars, because the system's month view it shows otherwise always
/// opens on, and marks, the day the test runs on. Its event details are drawn on their own. The
/// energy dashboard opens on today, whose date it writes, so it is drawn before it is set up; its
/// cards are drawn on their own, over a fixed day, by `DashboardEnergyCardSnapshotTests`.
enum DashboardPanelsSnapshotPage: String, CaseIterable {
    case calendarWithoutCalendars = "calendar-without-calendars"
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
    case profileSecurity = "profile-security"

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
            DashboardHistoryPage(host: host, address: "/history", title: "History") {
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
        case .profileGeneral:
            DashboardProfilePage(host: host, address: "/profile/general", title: "Profile") {
                Self.barItems
            } menuItems: {
                Self.menuItems
            }
        case .profileSecurity:
            DashboardProfilePage(host: host, address: "/profile/security", title: "Profile") {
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
        }
    }

    /// How much of the page is drawn: a phone's screen, or all of a long settings page.
    var size: CGSize {
        switch self {
        case .profileGeneral: CGSize(width: PanelSnapshotRenderer.phone.width, height: 1800)
        case .profileSecurity: CGSize(width: PanelSnapshotRenderer.phone.width, height: 1600)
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
