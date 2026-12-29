import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that shares a Matter device with another controller
/// (`dialog-matter-open-commissioning-window`): what sharing does and the warning not to share
/// the code, the button that opens the device's commissioning window, then the code to scan and
/// its digits to type (a tap copies them), or that opening it failed.
///
/// The frontend also hands the code to the phone's own Matter set-up where the app offers it
/// (Apple Home, or an app chooser); that hand-over is the app's, and is not drawn here.
struct MatterOpenCommissioningWindowSheet<Host: DashboardIntegrationsHost>: View {
    private enum Status {
        case idle
        case started
        case failed
    }

    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var status = Status.idle
    @State private var parameters: MatterCommissioningParameters?

    init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    var body: some View {
        IntegrationPageScroll {
            if let parameters {
                HAAlertView(FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowSuccess, alertType: .success)
                Text(FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowScanCode)
                HAQRCode(data: parameters.setupQRCode)
                    .frame(maxWidth: .infinity)
                Text(parameters.formattedManualCode)
                    .haFont(.system(size: 24, weight: .medium, design: .monospaced))
                    .frame(maxWidth: .infinity)
                    .textSelection(.enabled)
            } else {
                switch status {
                case .idle:
                    Text(FrontendStrings.format(
                        FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowDescription,
                        [
                            "startCommissioning": FrontendStrings
                                .uiPanelConfigMatterOpenCommissioningWindowStartCommissioning,
                        ]
                    ))
                    Text(FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowPreventMisuseDescription)
                        .italic()
                case .started:
                    HAProgressBar(label: FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowInProgress)
                    Text(FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowInProgress)
                        .bold()
                case .failed:
                    HAAlertView(FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowFailed, alertType: .error)
                }
            }
        }
        .dashboardBottomButtons {
            if let parameters {
                bar(FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowCopyCode) {
                    UIPasteboard.general.string = parameters.setupManualCode
                }
            } else if status == .idle {
                bar(FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowStartCommissioning) {
                    Task {
                        await open()
                    }
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
    }

    private func bar(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.primaryButton)
    }

    private func open() async {
        status = .started
        if case let .success(value) = await host.integrations(.matter(.openCommissioningWindow(deviceId: deviceId))),
           let read = MatterCommissioningParameters(value: value) {
            parameters = read
        } else {
            status = .failed
        }
    }
}

#Preview {
    NavigationStack {
        MatterOpenCommissioningWindowSheet(host: DashboardIntegrationsPreviewFixtures.host(), deviceId: "matter-1")
    }
}
