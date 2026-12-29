import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SwiftUI

/// The Z-Wave panel's pages in the states the snapshot tests draw them, on the fixture host, each
/// in the stack it is pushed on or the sheet it is shown in.
enum ZWaveJSSnapshotPage: String, CaseIterable {
    case picker
    case dashboard
    case dashboardOffline = "dashboard-offline"
    case dashboardSetupFailed = "dashboard-setup-failed"
    case networkInfo = "network-info"
    case options
    case statistics
    case logs
    case provisioned
    case nodeConfig = "node-config"
    case addNodeMethods = "add-node-methods"
    case addNodeInterviewing = "add-node-interviewing"
    case removeNode = "remove-node"
    case removeNodeFinished = "remove-node-finished"
    case rebuildRoutes = "rebuild-routes"
    case hardReset = "hard-reset"
    case visualization
    case reinterviewNode = "reinterview-node"
    case rebuildNodeRoutes = "rebuild-node-routes"
    case refreshNodeValues = "refresh-node-values"

    /// Taller than a phone where the page is long, so the whole of it is drawn.
    var size: CGSize {
        switch self {
        case .dashboard, .dashboardOffline, .nodeConfig, .provisioned, .statistics: CGSize(width: 402, height: 1700)
        default: PanelSnapshotRenderer.phone
        }
    }

    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let zwave = host.integrationsServer.zwaveJS
        let entry = DashboardZWaveJSPreviewFixtures.entryId
        NavigationStack {
            switch self {
            case .picker:
                let _ = host.integrationsServer.configEntries += [[
                    "entry_id": "02ZWAVE", "domain": "zwave_js", "title": "Garden", "source": "user", "state": "loaded",
                ]]
                ZWaveJSEntryPickerPage(host: host)
            case .dashboard:
                ZWaveJSDashboardPage(host: host, entryId: entry)
            case .dashboardOffline:
                let _ = zwave.clientState = "disconnected"
                ZWaveJSDashboardPage(host: host, entryId: entry)
            case .dashboardSetupFailed:
                let _ = host.integrationsServer.configEntries = [[
                    "entry_id": .string(entry), "domain": "zwave_js", "title": "Z-Wave JS", "source": "user",
                    "state": "setup_retry", "reason": "Failed to connect: cannot connect to host",
                ]]
                ZWaveJSDashboardPage(host: host, entryId: entry)
            case .networkInfo:
                ZWaveJSNetworkInfoPage(host: host, entryId: entry)
            case .options:
                ZWaveJSOptionsPage(host: host, entryId: entry)
            case .statistics:
                ZWaveJSControllerStatisticsPage(host: host, entryId: entry)
            case .logs:
                ZWaveJSLogsPage(host: host, entryId: entry)
            case .provisioned:
                ZWaveJSProvisionedPage(host: host, entryId: entry)
            case .nodeConfig:
                ZWaveJSNodeConfigPage(host: host, deviceId: "zwave-5")
            case .addNodeMethods:
                ZWaveJSAddNodeSheet(host: host, entryId: entry)
            case .addNodeInterviewing:
                let _ = zwave.supportsSmartStart = false
                ZWaveJSAddNodeSheet(host: host, entryId: entry)
            case .removeNode:
                ZWaveJSRemoveNodeSheet(host: host, entryId: entry)
            case .removeNodeFinished:
                ZWaveJSRemoveNodeSheet(host: host, entryId: entry, skipsConfirmation: true)
            case .rebuildRoutes:
                ZWaveJSRebuildNetworkRoutesSheet(host: host, entryId: entry)
            case .hardReset:
                ZWaveJSHardResetControllerSheet(host: host, entryId: entry)
            case .visualization:
                ZWaveJSRouteView(route: .visualization(configEntry: entry), host: host)
            case .reinterviewNode:
                ZWaveJSReinterviewNodeSheet(host: host, deviceId: "zwave-5")
            case .rebuildNodeRoutes:
                ZWaveJSRebuildNodeRoutesSheet(host: host, deviceId: "zwave-5")
            case .refreshNodeValues:
                ZWaveJSRefreshNodeValuesSheet(host: host, deviceId: "zwave-5")
            }
        }
        .integrationsDestination(host: host)
        .environmentObject(host.context)
        // The bar that sweeps is held midway, to be drawn in the same place each time.
        .environment(\.haProgressBarFixedPhase, 0.375)
    }
}
