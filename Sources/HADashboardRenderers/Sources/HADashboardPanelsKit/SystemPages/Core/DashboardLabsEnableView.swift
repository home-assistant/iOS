import HADashboardUIKit
import SwiftUI

/// Asking before a preview feature is turned on (`dialog-labs-preview-feature-enable`), in a
/// sheet's stack: what turning it on means, and on a server that backs up, whether to back up
/// first (as the automatic backups do when they are set up, by hand otherwise).
struct DashboardLabsEnableView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let confirmation: String
    private let onConfirm: (_ createBackup: Bool) -> Void
    @State private var createBackup = false
    /// What the backup switch says; `nil` on a server that does not back up.
    @State private var backup: (title: String, description: String)?

    init(host: Host, confirmation: String, onConfirm: @escaping (_ createBackup: Bool) -> Void) {
        self.host = host
        self.confirmation = confirmation
        self.onConfirm = onConfirm
    }

    private var strings: SystemPagesCoreStrings {
        pagesStrings.core
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                HAMarkdownText(confirmation)
                if let backup {
                    HAListItemSwitch(headline: backup.title, supportingText: backup.description, isOn: $createBackup)
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .dashboardBottomButtons {
            Button {
                onConfirm(createBackup)
                dismiss()
            } label: {
                Text(strings.labsEnable)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primaryButton)
        }
        .navigationTitle(strings.labsEnableTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(panelStrings.cancelLabel) {
                    dismiss()
                }
            }
        }
        .task {
            await load()
        }
    }

    /// `_fetchBackupConfig` and `_computeCreateBackupTexts`: with a Supervisor the switch starts
    /// as the Supervisor backs up before it updates Core; the words are the automatic backups'
    /// when they are set up.
    private func load() async {
        let components = await SystemPagesComponents.load(host)
        guard components.contains("backup") else {
            return
        }
        if components.contains("hassio"),
           case let .success(value) = await host.systemPages(.supervisorUpdateConfig) {
            createBackup = value["core_backup_before_update"]?.boolValue ?? false
        }
        guard case let .success(value) = await host.systemPages(.backupConfig) else {
            backup = (strings.labsBackupManual, strings.labsBackupManualDescription)
            return
        }
        let settings = BackupSettings(value: value)
        let config = value["config"] ?? value
        if settings.automaticBackupsConfigured, settings.password?.isEmpty == false, !settings.agentIds.isEmpty {
            let last = config["last_completed_automatic_backup"]?.stringValue.flatMap(BackupsInfo.date(from:))
            let formatter = RelativeDateTimeFormatter()
            formatter.locale = locale
            let relative = last.map { formatter.localizedString(for: $0, relativeTo: now ?? Date()) }
            backup = (
                strings.labsBackupAutomatic,
                relative.map(strings.labsBackupAutomaticLast) ?? strings.labsBackupAutomaticNone
            )
        } else {
            backup = (strings.labsBackupManual, strings.labsBackupManualDescription)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardLabsEnableView(
            host: DashboardSystemPagesPreviewHost(),
            confirmation: "This preview feature is stable but may evolve based on feedback."
        ) { _ in }
    }
}
