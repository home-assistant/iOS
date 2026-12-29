import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that moves the Zigbee network to another channel (`dialog-zha-change-channel`), in a
/// sheet with a navigation stack of its own: the warning that the migration is experimental, what
/// to do first, the new channel ("Smart" lets the coordinator choose), and the button that does
/// it. Moving a network cuts its devices off until they follow, so the request is one that cannot
/// be taken back: the sheet with its warning is the question, as the frontend's dialog is, and it
/// cannot be left while the network moves. Once moved, it says the devices will re-join.
struct ZHAChangeChannelSheet<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    /// `0` stands for "Smart" (`auto`).
    @State private var channel = 0
    @State private var isMigrating = false
    @State private var isDone = false
    @State private var error: String?
    private let onChanged: () -> Void

    init(host: Host, onChanged: @escaping () -> Void = {}) {
        self.host = host
        self.onChanged = onChanged
    }

    var body: some View {
        IntegrationPageScroll {
            HAAlertView(
                FrontendStrings.uiPanelConfigZhaChangeChannelDialogMigrationWarning,
                title: FrontendStrings.uiPanelConfigZhaChangeChannelDialogMigrationWarningTitle,
                alertType: .warning
            )
            Text(FrontendStrings.uiPanelConfigZhaChangeChannelDialogDescription)
            Text(FrontendStrings.uiPanelConfigZhaChangeChannelDialogSmartExplanation)
            HASelect(
                label: FrontendStrings.uiPanelConfigZhaChangeChannelDialogNewChannel,
                options: [HASelectOption(id: 0, title: FrontendStrings.uiPanelConfigZhaChangeChannelDialogChannelAuto)]
                    + ZHANetworkSettings.channels.map { HASelectOption(id: $0, title: String($0)) },
                selection: $channel
            )
            .disabled(isMigrating)
        }
        .dashboardBottomButtons {
            HAProgressButton(
                FrontendStrings.uiPanelConfigZhaChangeChannelDialogChangeChannel,
                state: isMigrating ? .inProgress : .idle
            ) {
                Task {
                    await change()
                }
            }
            .disabled(isMigrating)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZhaChangeChannelDialogTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(panelStrings.cancelLabel) {
                    dismiss()
                }
                .disabled(isMigrating)
            }
        }
        .interactiveDismissDisabled(isMigrating)
        .integrationError($error)
        .alert(FrontendStrings.uiPanelConfigZhaChangeChannelDialogChannelHasBeenChanged, isPresented: $isDone) {
            Button(panelStrings.okLabel, role: .cancel) {
                dismiss()
            }
        } message: {
            Text(FrontendStrings.uiPanelConfigZhaChangeChannelDialogDevicesWillRejoin)
        }
    }

    private func change() async {
        isMigrating = true
        defer { isMigrating = false }
        switch await host.integrations(.zha(.changeChannel(channel == 0 ? nil : channel))) {
        case .success:
            onChanged()
            isDone = true
        case let .failure(failure):
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        ZHAChangeChannelSheet(host: DashboardIntegrationsPreviewFixtures.host())
    }
}
