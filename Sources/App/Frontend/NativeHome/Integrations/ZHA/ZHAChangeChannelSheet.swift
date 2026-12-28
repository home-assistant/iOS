import HADashboardPanelsKit
import SwiftUI

/// The dialog that moves the Zigbee network to another channel (`dialog-zha-change-channel`), in a
/// sheet with a navigation stack of its own: the warning that the migration is experimental, what
/// to do first, the new channel ("Smart" lets the coordinator choose), and the button that does
/// it. Moving a network cuts its devices off until they follow, so the request is one that cannot
/// be taken back: the sheet with its warning is the question, as the frontend's dialog is, and it
/// cannot be left while the network moves. Once moved, it says the devices will re-join.
struct ZHAChangeChannelSheet<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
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

    private var strings: DashboardZHAStrings {
        integrationsStrings.zha
    }

    var body: some View {
        IntegrationPageScroll {
            HAAlertView(
                strings.changeChannelDialogMigrationWarning,
                title: strings.changeChannelDialogMigrationWarningTitle,
                alertType: .warning
            )
            Text(strings.changeChannelDialogDescription)
            Text(strings.changeChannelDialogSmartExplanation)
            HASelect(
                label: strings.changeChannelDialogNewChannel,
                options: [HASelectOption(id: 0, title: strings.changeChannelDialogChannelAuto)]
                    + ZHANetworkSettings.channels.map { HASelectOption(id: $0, title: String($0)) },
                selection: $channel
            )
            .disabled(isMigrating)
        }
        .dashboardBottomButtons {
            HAProgressButton(strings.changeChannelDialogChangeChannel, state: isMigrating ? .inProgress : .idle) {
                Task {
                    await change()
                }
            }
            .disabled(isMigrating)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(strings.changeChannelDialogTitle)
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
        .alert(strings.changeChannelDialogChannelHasBeenChanged, isPresented: $isDone) {
            Button(panelStrings.okLabel, role: .cancel) {
                dismiss()
            }
        } message: {
            Text(strings.changeChannelDialogDevicesWillRejoin)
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
