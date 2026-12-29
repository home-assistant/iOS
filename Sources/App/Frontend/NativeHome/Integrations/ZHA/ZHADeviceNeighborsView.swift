import HADashboardPanelsKit
import Shared
import SwiftUI

/// The neighbours a Zigbee router or the coordinator reports (`zha-device-neighbors`), which the
/// frontend draws as a table: each with its name when the network knows it (its address
/// otherwise), and its link quality, relationship and depth.
struct ZHADeviceNeighborsView<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    private let device: ZHADevice
    @State private var names: [String: String] = [:]
    @State private var hasFailed = false

    init(host: Host, device: ZHADevice) {
        self.host = host
        self.device = device
    }

    var body: some View {
        Text(FrontendStrings.uiPanelConfigZhaDevicePageTabDescriptionsNeighbors)
            .haFont(.system(size: 14))
            .foregroundStyle(.secondary)
        if hasFailed {
            HAAlertView(FrontendStrings.uiPanelConfigZhaNeighborsLoadFailed, alertType: .error)
        }
        HAGroupedList {
            if device.neighbors.isEmpty {
                HAGroupedListNote(FrontendStrings.uiPanelConfigZhaNeighborsNoNeighbors)
            }
            ForEach(device.neighbors) { neighbor in
                HAListItemValue(label: names[neighbor.ieee] ?? neighbor.ieee) {
                    Text([
                        "\(FrontendStrings.uiPanelConfigZhaNeighborsLqi) \(neighbor.lqi)",
                        neighbor.relationship,
                        "\(FrontendStrings.uiPanelConfigZhaNeighborsDepth) \(neighbor.depth)",
                    ].joined(separator: " · "))
                }
            }
        }
        .task(id: device.ieee) {
            switch await host.integrations(.zha(.devices)) {
            case let .success(value):
                names = Dictionary(
                    ZHADevice.list(from: value).map { ($0.ieee, $0.displayName) },
                    uniquingKeysWith: { first, _ in first }
                )
            case .failure:
                hasFailed = true
            }
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return IntegrationPageScroll {
        ZHADeviceNeighborsView(
            host: host,
            device: ZHADevice(
                ieee: DashboardZHAPreviewFixtures.plugIEEE,
                name: "Plug",
                neighbors: [ZHANeighbor(
                    ieee: DashboardZHAPreviewFixtures.coordinatorIEEE,
                    lqi: "220",
                    depth: "0",
                    relationship: "Parent"
                )]
            )
        )
    }
    .environmentObject(host.context)
}
