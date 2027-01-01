import HADashboardUIKit
import SwiftUI

/// A backup's details (`ha-config-backup-details`), pushed from the backups page: its type, size
/// and date, what it holds, and where it is kept, encrypted or not.
struct DashboardBackupDetailView: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.locale) private var locale
    @EnvironmentObject private var context: DashboardContext
    let backup: BackupSummary

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    var body: some View {
        HAInsetList {
            Section(strings.backupDetailsTitle) {
                LabeledContent(
                    strings.backupType,
                    value: backup.isAutomatic ? strings.backupTypeAutomatic : strings
                        .backupTypeManual
                )
                LabeledContent(
                    strings.backupSize,
                    value: DashboardBackupSupport.size(backup.size, locale: locale)
                )
                LabeledContent(
                    strings.backupCreated,
                    value: context.presenter.dateTimeText(backup.date)
                )
            }
            Section {
                if backup.includesHomeAssistant {
                    LabeledContent(
                        "Home Assistant",
                        value: backup.includesDatabase ? strings.backupSettingsAndHistory : strings.backupSettings
                    )
                }
                if let version = backup.homeAssistantVersion {
                    LabeledContent("Core", value: version)
                }
                if !backup.apps.isEmpty {
                    LabeledContent(strings.backupApps, value: backup.apps.formatted(.list(type: .and).locale(locale)))
                }
                ForEach(backup.folders, id: \.self) { folder in
                    Text(folderName(folder))
                }
            }
            Section(strings.backupLocations) {
                ForEach(backup.locations) { location in
                    HStack {
                        Text(name(of: location))
                        Spacer(minLength: 8)
                        Group {
                            if backup.failedAgentIds.contains(location.agentId) {
                                Text(strings.backupFailed)
                                    .foregroundStyle(Color.haErrorColor)
                            } else {
                                Label(
                                    location.isProtected ? strings.backupEncrypted : strings.backupUnencrypted,
                                    systemSymbol: location.isProtected ? .lockFill : .lockOpen
                                )
                            }
                        }
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle(backup.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    /// The agent as the frontend names it: this system, or the integration that keeps it.
    private func name(of location: BackupLocation) -> String {
        location.isLocal ? strings.backupThisSystem : context.presenter.integrationName(location.domain)
    }

    private func folderName(_ folder: String) -> String {
        switch folder {
        case "media": strings.backupMedia
        case "share": strings.backupShareFolder
        case "ssl": strings.backupSSL
        case "addons/local": strings.backupLocalApps
        default: folder
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupDetailView(backup: BackupSummary(
            id: "a",
            name: "Automatic backup 2026.12.1",
            date: Date(),
            locations: [BackupLocation(agentId: "backup.local", size: 412_000_000, isProtected: true)],
            isAutomatic: true,
            homeAssistantVersion: "2026.12.1",
            folders: ["media"]
        ))
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
