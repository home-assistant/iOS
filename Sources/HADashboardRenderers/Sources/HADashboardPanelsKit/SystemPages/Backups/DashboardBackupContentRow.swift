import HADashboardUIKit
import SwiftUI

/// A backup in a list (a row of `ha-config-backup-backups`' table): its name, when it was made and
/// how, and its size.
struct DashboardBackupContentRow: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    let backup: BackupContent
    let hasSupervisor: Bool
    let presenter: DashboardEntityPresenter

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(backup.name)
                    .haTextStyle(.primary)
                Text(
                    presenter.mediumDateTimeText(backup.date)
                        + " · \(pagesStrings.backup.name(of: backup.type(hasSupervisor: hasSupervisor)))"
                )
                .haFont(.footnote)
                .haTextStyle(.secondary)
            }
            Spacer(minLength: 8)
            if backup.hasFailures {
                MaterialDesignIconsImage(icon: .alertCircleOutlineIcon, size: 18)
                    .foregroundStyle(Color.haErrorColor)
            }
            Text(DashboardBackupSupport.size(backup.size, locale: locale))
                .haFont(.subheadline)
                .haTextStyle(.secondary)
        }
        .haThemedFont()
    }
}

#Preview {
    List {
        DashboardBackupContentRow(
            backup: BackupContent(
                id: "a",
                name: "Automatic backup 2026.12.3",
                date: Date(),
                agents: [BackupContentAgent(id: "backup.local", size: 412_000_000, isProtected: true)],
                withAutomaticSettings: true
            ),
            hasSupervisor: false,
            presenter: DashboardPreviewFixtures.context.presenter
        )
    }
}
