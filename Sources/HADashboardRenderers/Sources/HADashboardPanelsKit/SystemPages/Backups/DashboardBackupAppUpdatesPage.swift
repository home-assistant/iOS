import HADashboardUIKit
import SwiftUI

/// What is backed up before an app's update (`ha-config-backup-app-update-backups`), under the
/// system's bar: whether it is, and how many of those backups are kept. A change is saved a
/// moment after it is made.
public struct DashboardBackupAppUpdatesPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @StateObject private var saver = DashboardSettingsSaver<SupervisorUpdateSettings>()
    @State private var draft = SupervisorUpdateSettings()
    @State private var error: String?

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    public var body: some View {
        HAInsetList {
            if let error {
                HAAlertView(error, alertType: .error)
                    .listRowInsets(EdgeInsets())
            }
            if saver.saved != nil {
                Section {
                    Picker(selection: $draft.backsUpApps) {
                        Text(strings.updateSkip).tag(false)
                        Text(strings.updateBackUp).tag(true)
                    } label: {
                        DashboardBackupLabel(strings.updatePreference, strings.updatePreferenceDescription)
                    }
                    if draft.backsUpApps {
                        Stepper(value: $draft.appBackupCopies, in: 1 ... 9999) {
                            DashboardBackupLabel(
                                "\(strings.retention): \(draft.appBackupCopies) \(strings.unitBackups)",
                                strings.appUpdateRetentionDescription
                            )
                        }
                    }
                } header: {
                    Text("\(strings.appUpdateBackupsDescription)\n\n\(strings.appUpdateLocalOnly)")
                        .haFont(.subheadline)
                        .textCase(nil)
                }
            }
        }
        .overlay {
            if saver.saved == nil, error == nil {
                ProgressView()
            }
        }
        .navigationTitle(strings.appUpdateBackups)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await load()
        }
        .task(id: draft) {
            guard saver.needsSaving(draft) else {
                return
            }
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else {
                return
            }
            save(draft)
        }
        .onDisappear {
            // Leaving before the pause is over keeps the change, as the frontend's debounce does.
            if saver.needsSaving(draft) {
                save(draft)
            }
        }
    }

    private func load() async {
        switch await host.systemPages(.supervisorUpdateConfig) {
        case let .success(value):
            let settings = SupervisorUpdateSettings(value: value)
            draft = settings
            saver.read(settings)
        case let .failure(failure):
            error = strings.appUpdateLoadError(failure.message ?? panelStrings.errorLabel)
        }
    }

    private func save(_ settings: SupervisorUpdateSettings) {
        error = nil
        saver.save(settings) { sent in
            await host.systemPages(.setSupervisorUpdateConfig(sent))
        } onFailure: { failure, refused in
            error = strings.appUpdateSaveError(failure.message ?? panelStrings.errorLabel)
            // What was changed since is kept, and saved in its turn.
            if draft == refused, let saved = saver.saved {
                draft = saved
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupAppUpdatesPage(host: DashboardSystemPagesPreviewHost())
    }
}
