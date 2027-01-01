import HADashboardUIKit
import SwiftUI

/// Where a backup made by the Supervisor's actions goes (`dialog-local-backup-location`), in a
/// sheet's stack: the data disk, or one of the storages used for backups.
struct DashboardBackupDefaultLocationView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var options: BackupMountOptions?
    /// The storage chosen; `nil` for the data disk.
    @State private var choice: String?
    @State private var isSaving = false
    @State private var error: String?

    init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    var body: some View {
        HAInsetList {
            if let options {
                Section {
                    Picker(strings.defaultLocation, selection: $choice) {
                        if options.offersDataDiskFirst {
                            dataDisk
                        }
                        ForEach(options.mounts) { mount in
                            Label {
                                DashboardBackupLabel(mount.name, mount.summary)
                            } icon: {
                                MaterialDesignIconsImage(icon: .backupRestoreIcon, size: 24)
                            }
                            .tag(Optional(mount.name))
                        }
                        if !options.offersDataDiskFirst {
                            dataDisk
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    Text(strings.defaultLocationDescription)
                        .haFont(.subheadline)
                        .textCase(nil)
                }
                HAAlertView(strings.defaultLocationNote, alertType: .info)
                    .listRowInsets(EdgeInsets())
            }
            if let error {
                HAAlertView(error, alertType: .error)
                    .listRowInsets(EdgeInsets())
            }
        }
        .overlay {
            if options == nil, error == nil {
                ProgressView()
            }
        }
        .navigationTitle(strings.defaultLocationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(panelStrings.cancelLabel) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(strings.save) {
                    Task {
                        await save()
                    }
                }
                .disabled(isSaving || options == nil || choice == options?.defaultMount)
            }
        }
        .task {
            await load()
        }
    }

    private var dataDisk: some View {
        Label {
            Text(strings.useDataDisk)
        } icon: {
            MaterialDesignIconsImage(icon: .harddiskIcon, size: 24)
        }
        .tag(String?.none)
    }

    private func load() async {
        switch await host.systemPages(.supervisorMounts) {
        case let .success(value):
            let loaded = BackupMountOptions(value: value)
            options = loaded
            choice = loaded.defaultMount
        case .failure:
            error = strings.mountsFailed
        }
    }

    private func save() async {
        isSaving = true
        defer { isSaving = false }
        error = nil
        switch await host.systemPages(.setDefaultBackupMount(name: choice)) {
        case .success:
            dismiss()
        case let .failure(failure):
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupDefaultLocationView(host: DashboardSystemPagesPreviewHost())
    }
}
