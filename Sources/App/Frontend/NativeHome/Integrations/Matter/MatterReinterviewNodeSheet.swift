import HADashboardPanelsKit
import SwiftUI

/// The dialog that interviews a Matter device again (`dialog-matter-reinterview-node`): what it
/// is for, the button that starts it, then that it is under way (it goes on when the sheet is
/// left), and whether it completed or failed.
struct MatterReinterviewNodeSheet<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var status = MatterTaskStatus.idle

    init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    private var strings: DashboardMatterStrings {
        integrationsStrings.matter
    }

    var body: some View {
        MatterTaskSheetLayout(
            title: strings.reinterviewNodeTitle,
            introduction: strings.reinterviewNodeIntroduction,
            warning: strings.reinterviewNodeBatteryDeviceWarning,
            start: strings.reinterviewNodeStartReinterview,
            inProgress: strings.reinterviewNodeInProgress,
            background: strings.reinterviewNodeRunInBackground,
            failed: strings.reinterviewNodeInterviewFailed,
            status: status,
            onStart: {
                Task {
                    status = .started
                    switch await host.integrations(.matter(.interviewNode(deviceId: deviceId))) {
                    case .success: status = .finished
                    case .failure: status = .failed
                    }
                }
            }
        ) {
            HAAlertView(strings.reinterviewNodeInterviewComplete, alertType: .success)
        }
    }
}

#Preview {
    NavigationStack {
        MatterReinterviewNodeSheet(host: DashboardIntegrationsPreviewFixtures.host(), deviceId: "matter-1")
    }
}
