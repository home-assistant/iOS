import HADashboardPanelsKit
import Shared
import SwiftUI

/// The page of the Z-Wave panel at a route.
///
/// The network's map (`/config/zwave_js/visualization`) is a graph in the frontend and has no
/// native version yet: its address says so.
struct ZWaveJSRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: ZWaveJSRoute
    @ObservedObject private var host: Host

    init(route: ZWaveJSRoute, host: Host) {
        self.route = route
        self.host = host
    }

    var body: some View {
        switch route {
        case .picker:
            ZWaveJSEntryPickerPage(host: host)
        case let .dashboard(configEntry):
            ZWaveJSDashboardPage(host: host, entryId: configEntry)
        case let .add(configEntry):
            ZWaveJSAddNodeSheet(host: host, entryId: configEntry, isPushed: true)
        case let .statistics(configEntry):
            ZWaveJSControllerStatisticsPage(host: host, entryId: configEntry)
        case let .logs(configEntry):
            ZWaveJSLogsPage(host: host, entryId: configEntry)
        case let .provisioned(configEntry):
            ZWaveJSProvisionedPage(host: host, entryId: configEntry)
        case let .networkInfo(configEntry):
            ZWaveJSNetworkInfoPage(host: host, entryId: configEntry)
        case let .options(configEntry):
            ZWaveJSOptionsPage(host: host, entryId: configEntry)
        case let .nodeConfig(deviceId, _):
            ZWaveJSNodeConfigPage(host: host, deviceId: deviceId)
        case .visualization:
            HAEmptyStateView(
                icon: .vectorPolylineIcon,
                heading: FrontendStrings.uiPanelConfigZwaveJsNavigationVisualization,
                description: FrontendStrings.uiPanelConfigZwaveJsDashboardVisualizationDescription
            ) {}
                .navigationTitle(FrontendStrings.uiPanelConfigZwaveJsNavigationVisualization)
                .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZWaveJSRouteView(route: .picker, host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
