import HADashboardUIKit
import SwiftUI

/// What a backup holds, as switches (`ha-backup-config-data`): Home Assistant's settings and
/// history, and with a Supervisor the media, share and local apps folders and the apps.
struct DashboardBackupDataSection: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    /// `nil` where the settings are always included (the automatic backups).
    let includeHomeAssistant: Binding<Bool>?
    @Binding var includeDatabase: Bool
    @Binding var includeFolders: [String]
    @Binding var includeAllAddons: Bool
    let hasSupervisor: Bool

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    var body: some View {
        Section(strings.backupData) {
            if let includeHomeAssistant {
                row(strings.dataSettings, strings.dataSettingsDescription, isOn: includeHomeAssistant)
            } else {
                row(strings.dataSettings, strings.dataSettingsIncludedDescription, isOn: .constant(true))
                    .disabled(true)
            }
            row(strings.dataHistory, strings.dataHistoryDescription, isOn: $includeDatabase)
            if hasSupervisor {
                row(strings.media, strings.dataMediaDescription, isOn: folder(.media))
                row(strings.shareFolder, strings.dataShareDescription, isOn: folder(.share))
                row(strings.localApps, strings.dataLocalAppsDescription, isOn: folder(.localApps))
                Picker(selection: $includeAllAddons) {
                    Text(strings.appsAll).tag(true)
                    Text(strings.appsNone).tag(false)
                } label: {
                    label(strings.apps, strings.dataAppsDescription)
                }
            }
        }
        .toggleStyle(.haSwitch)
    }

    private func row(_ title: String, _ description: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            label(title, description)
        }
    }

    private func label(_ title: String, _ description: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(description)
                .haFont(.footnote)
                .haTextStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The folders are kept in the frontend's order: media, share, local apps.
    private func folder(_ folder: BackupFolder) -> Binding<Bool> {
        Binding(get: { includeFolders.contains(folder.rawValue) }, set: { isOn in
            var folders = Set(includeFolders)
            if isOn {
                folders.insert(folder.rawValue)
            } else {
                folders.remove(folder.rawValue)
            }
            includeFolders = [BackupFolder.media, .share, .localApps].map(\.rawValue).filter(folders.contains)
        })
    }
}

#Preview {
    List {
        DashboardBackupDataSection(
            includeHomeAssistant: .constant(true),
            includeDatabase: .constant(true),
            includeFolders: .constant(["media"]),
            includeAllAddons: .constant(true),
            hasSupervisor: true
        )
    }
}
