import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that interviews a Matter device again (`dialog-matter-reinterview-node`): what it
/// is for, the button that starts it, then that it is under way (it goes on when the sheet is
/// left), and whether it completed or failed.
struct MatterReinterviewNodeSheet<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var status = MatterTaskStatus.idle

    init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    var body: some View {
        MatterTaskSheetLayout(
            title: FrontendStrings.uiPanelConfigMatterReinterviewNodeTitle,
            introduction: FrontendStrings.uiPanelConfigMatterReinterviewNodeIntroduction,
            warning: FrontendStrings.uiPanelConfigMatterReinterviewNodeBatteryDeviceWarning,
            start: FrontendStrings.uiPanelConfigMatterReinterviewNodeStartReinterview,
            inProgress: FrontendStrings.uiPanelConfigMatterReinterviewNodeInProgress,
            background: FrontendStrings.uiPanelConfigMatterReinterviewNodeRunInBackground,
            failed: FrontendStrings.uiPanelConfigMatterReinterviewNodeInterviewFailed,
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
            HAAlertView(FrontendStrings.uiPanelConfigMatterReinterviewNodeInterviewComplete, alertType: .success)
        }
    }
}

#Preview {
    NavigationStack {
        MatterReinterviewNodeSheet(host: DashboardIntegrationsPreviewFixtures.host(), deviceId: "matter-1")
    }
}
