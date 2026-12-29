import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SwiftUI

/// The Zigbee panel's pages in the states the snapshot tests draw them, on the fixture host, each
/// in the stack it is pushed on or the sheet it is shown in.
enum ZHASnapshotPage: String, CaseIterable {
    case dashboard
    case dashboardNotLoaded = "dashboard-not-loaded"
    case dashboardFailed = "dashboard-failed"
    case networkInfo = "network-info"
    case changeChannel = "change-channel"
    case addDevices = "add-devices"
    case addDevicesEnded = "add-devices-ended"
    case groups
    case group
    case groupEmpty = "group-empty"
    case addGroup = "add-group"
    case addGroupMembers = "add-group-members"
    case device
    case deviceBindings = "device-bindings"
    case deviceSignature = "device-signature"
    case deviceNeighbors = "device-neighbors"
    case deviceNotFound = "device-not-found"
    case reconfigure
    case options
    case section
    case networkHealth = "network-health"
    case visualization

    /// Taller than a phone where the page is long, so the whole of it is drawn.
    var size: CGSize {
        switch self {
        case .dashboard, .device, .deviceBindings, .deviceSignature, .options, .networkHealth, .visualization:
            CGSize(width: 402, height: 1400)
        default:
            PanelSnapshotRenderer.phone
        }
    }

    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let zha = host.integrationsServer.zha
        NavigationStack {
            switch self {
            case .dashboard:
                ZHADashboardPage(host: host)
            case .dashboardNotLoaded:
                let _ = host.integrationsServer.configEntries = [[
                    "entry_id": "01ZHA", "domain": "zha", "title": "Zigbee", "source": "user",
                    "state": "setup_retry", "reason": "Failed to connect to the radio",
                ]]
                ZHADashboardPage(host: host)
            case .dashboardFailed:
                let _ = host.integrationsServer.refusal = DashboardPanelError(message: "Unknown command.")
                ZHADashboardPage(host: host)
            case .networkInfo:
                ZHANetworkInfoPage(host: host)
            case .changeChannel:
                ZHAChangeChannelSheet(host: host)
            case .addDevices:
                ZHAAddDevicesPage(host: host)
            case .addDevicesEnded:
                let _ = zha.permitMessages = nil
                ZHAAddDevicesPage(host: host)
            case .groups:
                ZHAGroupsPage(host: host)
            case .group:
                ZHAGroupPage(host: host, groupId: 2)
            case .groupEmpty:
                ZHAGroupPage(host: host, groupId: 5)
            case .addGroup:
                ZHAAddGroupPage(host: host)
            case .addGroupMembers:
                ZHAAddGroupMembersSheet(host: host, group: ZHAGroup(name: "All plugs", groupId: 5)) { _ in }
            case .device:
                ZHADevicePage(host: host, ieee: DashboardZHAPreviewFixtures.plugIEEE)
            case .deviceBindings:
                ZHADevicePage(host: host, ieee: DashboardZHAPreviewFixtures.plugIEEE, tab: .bindings)
            case .deviceSignature:
                ZHADevicePage(host: host, ieee: DashboardZHAPreviewFixtures.plugIEEE, tab: .signature)
            case .deviceNeighbors:
                ZHADevicePage(host: host, ieee: DashboardZHAPreviewFixtures.plugIEEE, tab: .neighbors)
            case .deviceNotFound:
                ZHADevicePage(host: host, ieee: "00:00:00:00:00:00:00:00")
            case .reconfigure:
                ZHAReconfigureSheet(
                    host: host,
                    device: ZHADevice(ieee: DashboardZHAPreviewFixtures.bulbIEEE, name: "Desk lamp")
                )
            case .options:
                ZHAOptionsPage(host: host)
            case .section:
                ZHAConfigSectionPage(host: host, sectionId: "zha_alarm_options")
            case .networkHealth:
                ZHANetworkHealthPage(host: host)
            case .visualization:
                ZHAVisualizationPage(host: host)
            }
        }
        .integrationsDestination(host: host)
        .environmentObject(host.context)
        // The bar that sweeps is held midway, to be drawn in the same place each time.
        .environment(\.haProgressBarFixedPhase, 0.375)
    }
}
