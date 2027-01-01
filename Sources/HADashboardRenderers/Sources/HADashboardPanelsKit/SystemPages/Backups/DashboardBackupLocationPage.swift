import HADashboardUIKit
import SwiftUI

/// A backup location's settings (`ha-config-backup-location`), under the system's bar: what the
/// location is, how many backups it keeps, and whether the backups made to it are encrypted, with
/// the button that turns the encryption on or off. Turning it off asks first, as the frontend does;
/// Home Assistant Link only takes encrypted backups, so it has no such button.
public struct DashboardBackupLocationPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    private let agentId: String
    /// The settings, once read; `nil` in it for a location the server does not know.
    @State private var state = DashboardSystemLoadState<BackupSettings?>.loading
    @State private var agents: [BackupAgent] = []
    /// How many backups the location keeps, as chosen here; `nil` when it follows the settings.
    @State private var ownRetention: BackupRetention?
    @StateObject private var saver = DashboardSettingsSaver<BackupRetention?>()
    @State private var isAskingToTurnOff = false
    @State private var failure: String?

    public init(host: Host, agentId: String) {
        self.host = host
        self.agentId = agentId
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    private var name: String {
        DashboardBackupSupport.name(of: agentId, among: agents, host: host, strings: strings)
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(.some(settings)):
                list(settings)
            case .loaded(.none):
                ScrollView {
                    HAAlertView(title: strings.locationNotFound, alertType: .warning) {
                        Text(strings.locationNotFoundDescription(agentId))
                    }
                    .padding(DesignSystem.Spaces.two)
                }
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(state.value == nil ? strings.locationTitle : name)
        .navigationBarTitleDisplayMode(.inline)
        .systemPagesFailureAlert($failure)
        // `showConfirmationDialog` of `_turnOffEncryption`: destructive, with the frontend's words.
        .alert(strings.encryptionTurnOffTitle, isPresented: $isAskingToTurnOff) {
            Button(strings.encryptionTurnOffAction, role: .destructive) {
                Task {
                    await setProtected(false)
                }
            }
            Button(panelStrings.cancelLabel, role: .cancel) {}
        } message: {
            Text(strings.encryptionTurnOffText)
        }
        .task {
            await load()
        }
        .task(id: ownRetention) {
            guard saver.needsSaving(ownRetention) else {
                return
            }
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else {
                return
            }
            saveRetention(ownRetention)
        }
        .onDisappear {
            // Leaving before the pause is over keeps the change, as the frontend's debounce does.
            if saver.needsSaving(ownRetention) {
                saveRetention(ownRetention)
            }
        }
    }

    private func list(_ settings: BackupSettings) -> some View {
        let isProtected = !settings.unprotectedAgentIds.contains(agentId)
        let isCloud = agentId == BackupAgent.cloud
        return HAInsetList {
            Section(strings.locationConfiguration) {
                Label {
                    Text(name)
                } icon: {
                    DashboardBackupLocationIcon(agentId: agentId)
                }
                if isCloud {
                    Text(strings.locationCloudDescription)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                } else {
                    retention(settings)
                }
            }
            Section {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isProtected ? strings.locationEncrypted : strings.locationUnencrypted)
                    Text(
                        !isProtected ? strings.locationUnencryptedDescription
                            : isCloud ? strings.locationEncryptedCloudDescription
                            : strings.locationEncryptedDescription
                    )
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
                }
                if !isProtected {
                    HAAlertView(title: strings.encryptionTurnedOff, alertType: .warning) {
                        Text(strings.encryptionTurnedOffWarning)
                    }
                    .listRowInsets(EdgeInsets())
                    Button(strings.encryptionTurnOn) {
                        Task {
                            await setProtected(true)
                        }
                    }
                } else if !isCloud {
                    Button(strings.encryptionTurnOff, role: .destructive) {
                        isAskingToTurnOff = true
                    }
                } else {
                    Button(strings.learnMore) {
                        host.context.perform(.openURL("https://www.nabucasa.com/config/backups/"))
                    }
                }
            } header: {
                Text(strings.locationEncryption)
            } footer: {
                Text(strings.locationEncryptionDescription)
            }
        }
    }

    /// How many backups the location keeps: as the settings say for all of them, or its own.
    @ViewBuilder
    private func retention(_ settings: BackupSettings) -> some View {
        if !settings.agentIds.contains(agentId) {
            HAAlertView(strings.locationRetentionInactive, alertType: .info)
                .listRowInsets(EdgeInsets())
        }
        Picker(selection: Binding(
            get: { DashboardBackupLocationRetentionPreset(ownRetention) },
            set: { ownRetention = $0.retention(from: ownRetention) }
        )) {
            Text(strings.retentionGlobal).tag(DashboardBackupLocationRetentionPreset.global)
            Text(strings.retentionForever).tag(DashboardBackupLocationRetentionPreset.forever)
            Text(strings.custom).tag(DashboardBackupLocationRetentionPreset.custom)
        } label: {
            DashboardBackupLabel(
                BackupAgent.isLocal(agentId) ? strings.retentionForThisSystem : strings.retentionFor(name),
                strings.retentionDescription
            )
        }
        if let own = ownRetention, DashboardBackupLocationRetentionPreset(own) == .custom {
            DashboardBackupCustomRetentionRow(retention: Binding(get: { own }, set: { ownRetention = $0 }))
        }
    }

    private func load() async {
        if case let .success(value) = await host.systemPages(.backupAgents) {
            agents = BackupAgent.list(value: value)
        }
        guard agents.contains(where: { $0.id == agentId }) else {
            state = .loaded(nil)
            return
        }
        switch await host.systemPages(.backupConfig) {
        case let .success(value):
            let settings = BackupSettings(value: value)
            ownRetention = settings.agentRetention[agentId]
            saver.read(ownRetention)
            state = .loaded(settings)
        case let .failure(error):
            state = .failed(error.message)
        }
    }

    /// `updateBackupConfig` with the location's `retention` alone; back to what the server holds
    /// when it refuses.
    private func saveRetention(_ retention: BackupRetention?) {
        saver.save(retention) { sent in
            await host.systemPages(.updateBackupConfig(BackupSettings.retention(of: agentId, sent)))
        } onFailure: { error, sent in
            failure = strings.locationSaveError(error.message ?? panelStrings.errorLabel)
            // What was changed since is kept, and saved in its turn.
            if ownRetention == sent, let saved = saver.saved {
                ownRetention = saved
            }
        }
    }

    /// `updateBackupConfig` with the location's `protected` alone, then the settings again.
    private func setProtected(_ isProtected: Bool) async {
        let update = BackupSettings.protection(of: agentId, isProtected: isProtected)
        switch await host.systemPages(.updateBackupConfig(update)) {
        case .success:
            if var settings = state.value.flatMap({ $0 }) {
                if isProtected {
                    settings.unprotectedAgentIds.remove(agentId)
                } else {
                    settings.unprotectedAgentIds.insert(agentId)
                }
                state = .loaded(settings)
            }
        case let .failure(error):
            failure = strings.locationSaveError(error.message ?? panelStrings.errorLabel)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupLocationPage(host: DashboardSystemPagesPreviewHost(), agentId: "google_drive.home")
    }
}
