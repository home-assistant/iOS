import HADashboardUIKit
import SwiftUI

/// The page at a route of the system's pages, the developer tools and the discovery browsers,
/// drawn on a host: with ``SystemPagesRoute/init(address:)``, all an app needs to draw them.
///
/// The page is drawn under a navigation bar the caller provides (pushed on a stack, or at the
/// root of a sheet's stack); ``SystemPagesRoute/systemInformation`` is a sheet's content, as the
/// frontend shows it in a dialog over the repairs.
public struct SystemPagesRouteView<Host: DashboardSystemPagesHost>: View {
    private let route: SystemPagesRoute
    @ObservedObject private var host: Host

    public init(route: SystemPagesRoute, host: Host) {
        self.route = route
        self.host = host
    }

    public var body: some View {
        // Each page is erased: one switch over every page's type overflows a device's
        // main-thread stack.
        page
    }

    private var page: AnyView {
        switch route {
        // Backups
        case .backupOverview:
            AnyView(DashboardBackupOverviewPage(host: host))
        case let .backups(query):
            AnyView(DashboardBackupsListPage(host: host, query: query))
        case let .backupDetails(id):
            AnyView(DashboardBackupDetailsPage(host: host, backupId: id))
        case .backupSettings:
            AnyView(DashboardBackupSettingsPage(host: host))
        case .backupAppUpdates:
            AnyView(DashboardBackupAppUpdatesPage(host: host))
        case let .backupLocation(agentId):
            AnyView(DashboardBackupLocationPage(host: host, agentId: agentId))
        // Developer tools and discovery
        case let .toolsState(query):
            AnyView(DashboardToolsStatesPage(host: host, link: ToolsStateLink(query: query)))
        case let .toolsStatistics(query):
            AnyView(DashboardToolsStatisticsPage(host: host, query: query))
        case let .dhcp(query):
            AnyView(DashboardDHCPBrowserPage(host: host, query: query))
        case let .ssdp(query):
            AnyView(DashboardSSDPBrowserPage(host: host, query: query))
        case let .zeroconf(query):
            AnyView(DashboardZeroconfBrowserPage(host: host, query: query))
        case let .logs(query):
            AnyView(DashboardSystemLogsPage(host: host, query: query))
        case .general:
            AnyView(DashboardSystemGeneralPage(host: host))
        case .systemInformation:
            AnyView(DashboardSystemInformationPage(host: host))
        case let .labs(query):
            AnyView(DashboardLabsPage(host: host, query: query))
        case .ai:
            AnyView(DashboardAITaskPage(host: host))
        case .entityIdFormat:
            AnyView(DashboardEntityIdFormatPage(host: host))
        // Machine: network, storage, hardware
        case .network:
            AnyView(DashboardNetworkSettingsPage(host: host))
        case .storage:
            AnyView(DashboardSystemStoragePage(host: host))
        case .hardware:
            AnyView(DashboardSystemHardwarePage(host: host))
        case .hardwareAll:
            AnyView(DashboardSystemHardwareAllRoute(host: host))
        // Drawn by the pages the kit already had; a link's `service` is written for the action.
        case let .toolsAction(query):
            AnyView(DashboardActionsToolPage(host: host, call: query["service"].map(ServerActionCall.init(action:))))
        case .toolsTemplate:
            AnyView(DashboardTemplateToolPage(host: host))
        case .toolsEvent:
            AnyView(DashboardEventsToolPage(host: host))
        }
    }
}

#Preview {
    NavigationStack {
        SystemPagesRouteView(route: .backupOverview, host: DashboardSystemPagesPreviewHost())
    }
}
