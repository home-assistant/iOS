import HADashboardUIKit
import SwiftUI

/// "Keep only <n> backups | days", the row a custom retention is set in.
struct DashboardBackupCustomRetentionRow: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Binding var retention: BackupRetention

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    var body: some View {
        let countsDays = retention.days != nil
        let value = retention.days ?? retention.copies ?? 3
        HStack {
            Stepper(
                "\(strings.keepOnly) \(value)",
                value: Binding(get: { value }, set: { new in
                    retention = countsDays ? BackupRetention(days: new) : BackupRetention(copies: new)
                }),
                in: 1 ... 9999
            )
            Picker(strings.retention, selection: Binding(get: { countsDays }, set: { days in
                retention = days ? BackupRetention(days: value) : BackupRetention(copies: value)
            })) {
                Text(strings.unitBackups).tag(false)
                Text(strings.unitDays).tag(true)
            }
            .labelsHidden()
        }
    }
}

#Preview {
    List {
        DashboardBackupCustomRetentionRow(retention: .constant(BackupRetention(days: 14)))
    }
}
