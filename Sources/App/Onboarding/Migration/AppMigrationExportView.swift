import Shared
import SwiftUI

/// The previous app's side of the handoff: confirm and package the setup, then stay as the only screen
/// until the user has checked the new app and deleted this one.
struct AppMigrationExportView: View {
    let state: AppMigrationExportState
    let summary: AppMigrationSummary
    var startedHere = false
    let transferAction: () -> Void
    let openNewAppAction: () -> Void
    let transferAgainAction: () -> Void
    let cancelAction: () -> Void

    var body: some View {
        switch state {
        case .preparing:
            AppMigrationProgressView(script: .export)
        case .idle:
            AppMigrationOverviewView(
                title: startedHere ? L10n.AppMigration.Overview.newAppTitle : L10n.AppMigration.Overview.title,
                subtitle: startedHere ? nil : L10n.AppMigration.Export.body,
                serversCaption: summary.serversDescription,
                actions: .transfer(state: .idle, transfer: transferAction, later: cancelAction)
            )
            .onAppear {
                AppMigrationHaptics.warning()
            }
        case let .failed(message):
            failure(title: L10n.AppMigration.Export.Failed.notTransferredTitle, description: message) {
                EmptyView()
            }
        case .failedAgain:
            failure(
                title: L10n.AppMigration.Export.FailedAgain.title,
                description: L10n.AppMigration.Export.FailedAgain.body
            ) {
                troubleshooting
            }
        case .handedOff:
            afterHandoff
        }
    }

    private func failure(
        title: String,
        description: String,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        BaseOnboardingView(
            illustration: {
                MaterialDesignIconsImage(icon: .alertCircleOutlineIcon, size: 96)
                    .foregroundStyle(.haErrorColor)
                    .padding(.top, DesignSystem.Spaces.two)
            },
            title: title,
            primaryDescription: description,
            content: content,
            primaryActionTitle: L10n.AppMigration.Export.Failed.retryButton,
            primaryAction: {
                AppMigrationHaptics.tap()
                transferAction()
            },
            primaryActionIdentifier: AccessibilityIdentifier.migrationExportTransfer.rawValue,
            secondaryActionTitle: L10n.AppMigration.Export.laterButton,
            secondaryAction: {
                AppMigrationHaptics.tap()
                cancelAction()
            }
        )
        .onAppear {
            AppMigrationHaptics.error()
        }
    }

    private var troubleshooting: some View {
        VStack(spacing: DesignSystem.Spaces.three) {
            CardView(cornerRadius: DesignSystem.CornerRadius.two) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    ForEach(Array(Self.troubleshootingSteps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.oneAndHalf) {
                            Text(index + 1, format: .number)
                                .font(DesignSystem.Font.body.bold())
                                .foregroundStyle(.haPrimary)
                            Text(step)
                                .font(DesignSystem.Font.body)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: .zero)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            Link(
                L10n.AppMigration.Export.FailedAgain.helpLink,
                destination: AppConstants.WebURLs.appTransferTroubleshooting
            )
            .font(DesignSystem.Font.body.bold())
            .tint(.haPrimary)
        }
    }

    private static var troubleshootingSteps: [String] {
        [
            L10n.AppMigration.Export.FailedAgain.Step.checkNewApp,
            L10n.AppMigration.Export.FailedAgain.Step.restartDevice,
            L10n.AppMigration.Export.FailedAgain.Step.openNewApp,
        ]
    }

    private var afterHandoff: some View {
        BaseOnboardingView(
            illustration: {
                CheckmarkDrawOnView(size: 96, tint: .haSuccessColor, animated: false)
                    .padding(.top, DesignSystem.Spaces.two)
            },
            title: L10n.AppMigration.Export.HandedOff.title,
            primaryDescription: L10n.AppMigration.Export.HandedOff.checkBody,
            primaryActionTitle: L10n.AppMigration.Export.HandedOff.openButton,
            primaryAction: openNewAppAction,
            primaryActionIdentifier: AccessibilityIdentifier.migrationExportOpenNewApp.rawValue,
            secondaryActionTitle: L10n.AppMigration.Export.HandedOff.transferAgainButton,
            secondaryAction: {},
            secondaryActionIdentifier: AccessibilityIdentifier.migrationExportTransferAgain.rawValue,
            secondaryActionConfirmation: BaseOnboardingConfirmation(
                title: L10n.AppMigration.Export.TransferAgainConfirmation.title,
                message: L10n.AppMigration.Export.TransferAgainConfirmation.resetBody,
                confirmTitle: L10n.AppMigration.Export.TransferAgainConfirmation.confirmButton,
                action: {
                    AppMigrationHaptics.warning()
                    transferAgainAction()
                }
            )
        )
        .onAppear {
            AppMigrationHaptics.success()
        }
    }
}

#Preview("Ready") {
    AppMigrationExportView(
        state: .idle,
        summary: .preview,
        transferAction: {},
        openNewAppAction: {},
        transferAgainAction: {},
        cancelAction: {}
    )
}

#Preview("Ready, started here") {
    AppMigrationExportView(
        state: .idle,
        summary: .preview,
        startedHere: true,
        transferAction: {},
        openNewAppAction: {},
        transferAgainAction: {},
        cancelAction: {}
    )
}

#Preview("Preparing") {
    AppMigrationExportView(
        state: .preparing,
        summary: .preview,
        transferAction: {},
        openNewAppAction: {},
        transferAgainAction: {},
        cancelAction: {}
    )
}

#Preview("Handed off") {
    AppMigrationExportView(
        state: .handedOff,
        summary: .preview,
        transferAction: {},
        openNewAppAction: {},
        transferAgainAction: {},
        cancelAction: {}
    )
}

#Preview("Failed") {
    AppMigrationExportView(
        state: .failed(message: L10n.AppMigration.Error.transferNotReceived),
        summary: .preview,
        transferAction: {},
        openNewAppAction: {},
        transferAgainAction: {},
        cancelAction: {}
    )
}

#Preview("Failed again") {
    AppMigrationExportView(
        state: .failedAgain,
        summary: .preview,
        transferAction: {},
        openNewAppAction: {},
        transferAgainAction: {},
        cancelAction: {}
    )
}
