import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that pings a Matter device (`dialog-matter-ping-node`): what a ping is for, the
/// button that sends it, then each of the device's addresses with whether it answered (a tap
/// copies the address), or that the ping failed or found no address.
struct MatterPingNodeSheet<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var status = MatterTaskStatus.idle
    @State private var result: MatterPingResult?

    init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    var body: some View {
        MatterTaskSheetLayout(
            title: FrontendStrings.uiPanelConfigMatterPingNodeTitle,
            introduction: FrontendStrings.uiPanelConfigMatterPingNodeIntroduction,
            warning: FrontendStrings.uiPanelConfigMatterPingNodeBatteryDeviceWarning,
            start: FrontendStrings.uiPanelConfigMatterPingNodeStartPing,
            inProgress: FrontendStrings.uiPanelConfigMatterPingNodeInProgress,
            failed: result == nil ? FrontendStrings.uiPanelConfigMatterPingNodePingFailed : FrontendStrings
                .uiPanelConfigMatterPingNodeNoIpFound,
            status: status,
            onStart: {
                Task {
                    await ping()
                }
            }
        ) {
            HAGroupedList(header: FrontendStrings.uiPanelConfigMatterPingNodePingComplete) {
                ForEach(result?.entries ?? []) { entry in
                    HAListItemButton(
                        headline: entry.address,
                        icon: entry.isReachable ? .checkCircleOutlineIcon : .alertCircleOutlineIcon,
                        endIcon: .contentCopyIcon
                    ) {
                        UIPasteboard.general.string = entry.address
                    }
                    .accessibilityHint(FrontendStrings.uiCommonCopy)
                }
            }
        }
    }

    /// As the frontend: a ping that answers with no address at all has failed.
    private func ping() async {
        status = .started
        switch await host.integrations(.matter(.pingNode(deviceId: deviceId))) {
        case let .success(value):
            let read = MatterPingResult(value: value)
            result = read
            status = read.entries.isEmpty ? .failed : .finished
        case .failure:
            result = nil
            status = .failed
        }
    }
}

#Preview {
    NavigationStack {
        MatterPingNodeSheet(host: DashboardIntegrationsPreviewFixtures.host(), deviceId: "matter-1")
    }
}
