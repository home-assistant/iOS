import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that resets a Z-Wave controller to its factory settings
/// (`dialog-zwave_js-hard-reset-controller`), in a sheet with a navigation stack of its own: what
/// the reset does, "Continue", then the frontend's second question in an alert before anything is
/// sent, the reset under way, and that it is done. The reset forgets every device of the network
/// and cannot be taken back, which is why it is asked twice, as the frontend asks.
///
/// Once done the frontend goes to the controller's new device; `onReset` is told its id.
struct ZWaveJSHardResetControllerSheet<Host: DashboardIntegrationsHost>: View {
    private enum Status {
        case notStarted
        case inProgress
        case done
    }

    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    private let entryId: String
    private let onReset: (String?) -> Void
    @State private var status = Status.notStarted
    @State private var confirmation: IntegrationConfirmation?
    @State private var error: String?

    /// - Parameter onReset: told the id of the controller's device in the registry once the
    ///   controller was reset.
    init(host: Host, entryId: String, onReset: @escaping (String?) -> Void = { _ in }) {
        self.host = host
        self.entryId = entryId
        self.onReset = onReset
    }

    var body: some View {
        IntegrationPageScroll {
            HStack(alignment: .top, spacing: DesignSystem.Spaces.two) {
                switch status {
                case .notStarted:
                    MaterialDesignIconsImage(icon: .alertCircleIcon, size: 48)
                        .foregroundStyle(Color.haErrorColor)
                    Text(FrontendStrings.uiPanelConfigZwaveJsHardResetControllerNotStartedBody)
                case .inProgress:
                    ProgressView()
                        .frame(width: 48, height: 48)
                    Text(FrontendStrings.uiPanelConfigZwaveJsHardResetControllerInProgressBody)
                case .done:
                    MaterialDesignIconsImage(icon: .checkCircleIcon, size: 48)
                        .foregroundStyle(Color.haSuccessColor)
                    Text(FrontendStrings.uiPanelConfigZwaveJsHardResetControllerDoneBody)
                }
            }
        }
        .dashboardBottomButtons {
            if status == .notStarted {
                Button {
                    // The frontend's second question has no title: its text is the question.
                    confirmation = IntegrationConfirmation(
                        title: FrontendStrings.uiPanelConfigZwaveJsHardResetControllerConfirmation,
                        confirm: FrontendStrings.uiCommonContinue
                    ) {
                        await reset()
                    }
                } label: {
                    Text(FrontendStrings.uiCommonContinue)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.negativeButton)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .interactiveDismissDisabled(status == .inProgress)
        .integrationConfirmation($confirmation)
        .integrationError($error)
    }

    private var title: String {
        switch status {
        case .notStarted: FrontendStrings.uiPanelConfigZwaveJsHardResetControllerNotStartedTitle
        case .inProgress: FrontendStrings.uiPanelConfigZwaveJsHardResetControllerInProgressTitle
        case .done: FrontendStrings.uiPanelConfigZwaveJsHardResetControllerDoneTitle
        }
    }

    private func reset() async {
        status = .inProgress
        switch await host.integrations(.zwaveJS(.hardResetController(entryId: entryId))) {
        case let .success(deviceId):
            status = .done
            onReset(deviceId.stringValue)
        case let .failure(failure):
            status = .notStarted
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        ZWaveJSHardResetControllerSheet(
            host: DashboardIntegrationsPreviewFixtures.host(),
            entryId: DashboardZWaveJSPreviewFixtures.entryId
        )
    }
}
