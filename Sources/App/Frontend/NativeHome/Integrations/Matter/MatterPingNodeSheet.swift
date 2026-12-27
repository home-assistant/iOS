import HADashboardPanelsKit
import SwiftUI

/// The dialog that pings a Matter device (`dialog-matter-ping-node`): what a ping is for, the
/// button that sends it, then each of the device's addresses with whether it answered (a tap
/// copies the address), or that the ping failed or found no address.
struct MatterPingNodeSheet<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var status = MatterTaskStatus.idle
    @State private var result: MatterPingResult?

    init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    private var strings: DashboardMatterStrings {
        integrationsStrings.matter
    }

    var body: some View {
        MatterTaskSheetLayout(
            title: strings.pingNodeTitle,
            introduction: strings.pingNodeIntroduction,
            warning: strings.pingNodeBatteryDeviceWarning,
            start: strings.pingNodeStartPing,
            inProgress: strings.pingNodeInProgress,
            failed: result == nil ? strings.pingNodePingFailed : strings.pingNodeNoIpFound,
            status: status,
            onStart: {
                Task {
                    await ping()
                }
            }
        ) {
            HAGroupedList(header: strings.pingNodePingComplete) {
                ForEach(result?.entries ?? []) { entry in
                    HAListItemButton(
                        headline: entry.address,
                        icon: entry.isReachable ? .checkCircleOutlineIcon : .alertCircleOutlineIcon,
                        endIcon: .contentCopyIcon
                    ) {
                        UIPasteboard.general.string = entry.address
                    }
                    .accessibilityHint(integrationsStrings.copy)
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
