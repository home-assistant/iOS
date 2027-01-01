import HADashboardUIKit
import SwiftUI

/// Restoring a backup (`dialog-restore-backup`), in a sheet's stack: what is about to happen and
/// the button that does it, the encryption key when the one the system holds is not the backup's,
/// then how far the restore is until the server restarts into what the backup held.
struct DashboardBackupRestoreView<Host: DashboardSystemPagesHost>: View {
    private enum Step {
        case confirm, encryption, progress
    }

    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let backup: BackupContent
    private let selection: BackupRestoreSelection
    @State private var step: Step?
    @State private var storedKey: String?
    @State private var userKey = ""
    @State private var usedUserKey = false
    @State private var stage: String?
    @State private var failure: String?

    init(host: Host, backup: BackupContent, selection: BackupRestoreSelection) {
        self.host = host
        self.backup = backup
        self.selection = selection
    }

    /// A view on a step of its own, for previews and tests.
    init(host: Host, backup: BackupContent, selection: BackupRestoreSelection, asksForKey: Bool) {
        self.init(host: host, backup: backup, selection: selection)
        _step = State(initialValue: asksForKey ? .encryption : .confirm)
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if let failure {
                    HAAlertView(failure, alertType: .error)
                } else {
                    switch step {
                    case .confirm:
                        Text(strings.restoreConfirm)
                    case .encryption:
                        encryption
                    case .progress:
                        progress
                    case nil:
                        ProgressView()
                            .frame(maxWidth: .infinity, minHeight: 120)
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .dashboardBottomButtons {
            if failure == nil, step == .confirm || step == .encryption {
                Button {
                    Task {
                        await restore()
                    }
                } label: {
                    Text(strings.restore)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.negativeButton)
            }
        }
        .navigationTitle(strings.restoreDialogTitle)
        .navigationBarTitleDisplayMode(.inline)
        .interactiveDismissDisabled(step == .progress && failure == nil)
        .toolbar {
            if step != .progress || failure != nil {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .task {
            await start()
        }
    }

    @ViewBuilder
    private var encryption: some View {
        if usedUserKey {
            Text(strings.restoreIncorrectKey)
        } else if storedKey != nil {
            Text(strings.restoreDifferentKey)
            if selection.homeAssistant {
                HAAlertView(strings.restoreKeyWarning, alertType: .warning)
            }
        } else {
            Text(strings.restoreKeyDescription)
        }
        HAInput(label: strings.encryptionKey, text: $userKey, keepsCase: true, type: .password)
    }

    private var progress: some View {
        VStack(spacing: DesignSystem.Spaces.two) {
            ProgressView()
            Text(
                host.coreState == .running || stage != nil
                    ? stage.flatMap { strings.restoreStages[$0] } ?? strings.restoreRestoring
                    : strings.restoreRestarting
            )
        }
        .frame(maxWidth: .infinity, minHeight: 160)
    }

    /// `_initStep`: a backup encrypted where it is read from needs a key; without one stored on
    /// the system, it is asked for at once.
    private func start() async {
        guard step == nil else {
            return
        }
        let agentId = BackupAgent.preferredForDownload(backup.agents.map(\.id))
        guard backup.agents.first(where: { $0.id == agentId })?.isProtected == true else {
            step = .confirm
            return
        }
        if case let .success(value) = await host.systemPages(.backupConfig) {
            storedKey = BackupSettings(value: value).password.flatMap { $0.isEmpty ? nil : $0 }
        }
        step = storedKey == nil ? .encryption : .confirm
    }

    /// `_restoreBackup`: follows the manager while the server restores, and goes back to the key
    /// when the server says it was wrong.
    private func restore() async {
        failure = nil
        stage = nil
        let key = userKey.isEmpty ? storedKey : userKey
        guard let parameters = await selection.parameters(
            of: backup,
            password: key,
            hasSupervisor: SystemPagesComponents.hasSupervisor(host)
        ) else {
            return
        }
        step = .progress
        let events = Task {
            for await event in host.systemPagesEvents(.backupEvents) where follow(event) {
                // The subscription goes on for as long as it is listened to.
                break
            }
        }
        defer { events.cancel() }
        if case let .failure(error) = await host.systemPages(.restoreBackup(parameters)) {
            if BackupDownload.CheckFailure(code: error.code) == .passwordIncorrect {
                usedUserKey = !userKey.isEmpty
                step = .encryption
            } else {
                failure = error.message ?? strings.restoreFailed
            }
            return
        }
        // The server restarts into the backup: the sheet stays until it is back or it is closed.
        _ = await events.value
    }

    /// `_subscribeBackupEvents`' handler. Whether the restore is over.
    private func follow(_ event: HADashboardValue) -> Bool {
        guard let event = BackupManagerEvent(value: event), event.managerState == .restoreBackup else {
            return false
        }
        switch event.state {
        case "completed":
            dismiss()
            return true
        case "failed":
            failure = strings.restoreFailed
            return true
        case "in_progress":
            stage = event.stage
            return false
        default:
            return false
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupRestoreView(
            host: DashboardSystemPagesPreviewHost(),
            backup: SystemPagesBackupFixtures.automaticBackup,
            selection: BackupRestoreSelection(homeAssistant: true)
        )
    }
}
