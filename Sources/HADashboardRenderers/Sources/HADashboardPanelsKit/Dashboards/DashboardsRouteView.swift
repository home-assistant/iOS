import HADashboardUIKit
import SwiftUI

/// The page of an address of the dashboards slice (``DashboardsRoute``), to push where the address
/// was asked for. A My link is resolved against the server's integrations and says what the
/// frontend would say when it leads nowhere; where it leads is the host's to open
/// (`context.perform(.navigate(path:))`), since the page may be another slice's.
///
/// The profile's pages are drawn by ``DashboardProfilePage``, which brings its own navigation
/// stack and bar items: the host opens it itself, on the address.
public struct DashboardsRouteView<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var strings
    @ObservedObject private var host: Host
    private let route: DashboardsRoute

    public init(route: DashboardsRoute, host: Host) {
        self.route = route
        self.host = host
    }

    public var body: some View {
        switch route {
        case .dashboards:
            DashboardsManagementPage(host: host)
        case .resources:
            DashboardResourcesPage(host: host)
        case let .energy(route):
            DashboardEnergyConfigPage(host: host, route: route)
        case .profile:
            // Drawn by the host with `DashboardProfilePage`, as the type's comment says.
            HAEmptyStateView(icon: .accountIcon, description: strings.management.panelTitles["profile"]) {}
        case let .myLink(link):
            DashboardMyLinkPage(host: host, link: link)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardsRouteView(route: .dashboards, host: DashboardPanelsPreviewHost())
    }
}
