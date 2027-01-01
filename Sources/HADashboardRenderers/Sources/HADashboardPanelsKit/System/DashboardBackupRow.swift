import HADashboardUIKit
import SwiftUI

/// A backup in the backups page's list (`ha-config-backup-backups`' row): its name, when it was
/// made and how large it is, with a lock when it is encrypted everywhere it is kept.
struct DashboardBackupRow: View {
    @Environment(\.locale) private var locale
    let backup: BackupSummary
    let presenter: DashboardEntityPresenter

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(backup.name)
                    .haTextStyle(.primary)
                Text([
                    presenter.mediumDateTimeText(backup.date),
                    DashboardBackupSupport.size(backup.size, locale: locale),
                ].joined(separator: " · "))
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
            }
            Spacer(minLength: 8)
            if !backup.locations.isEmpty, backup.locations.allSatisfy(\.isProtected) {
                MaterialDesignIconsImage(icon: .lockIcon, size: 18)
                    .haTextStyle(.secondary)
            }
        }
        .haThemedFont()
    }
}

#Preview {
    List {
        DashboardBackupRow(backup: BackupSummary(
            id: "a",
            name: "Automatic backup 2026.12.1",
            date: Date(),
            locations: [BackupLocation(agentId: "backup.local", size: 412_000_000, isProtected: true)],
            isAutomatic: true
        ), presenter: DashboardPreviewFixtures.context.presenter)
    }
}
