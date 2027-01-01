import HADashboardUIKit
import SwiftUI

/// How the automatic backups went, and when the next one is (`ha-backup-overview-summary`).
struct DashboardBackupSummaryView: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    @Environment(\.dashboardPanelNow) private var now
    let overview: BackupOverview
    let presenter: DashboardEntityPresenter

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    private var reference: Date {
        now ?? Date()
    }

    var body: some View {
        let last = overview.lastAutomaticBackup
        let (icon, color, heading, description): (MaterialDesignIcons, Color, String, String) =
            if overview.lastAutomaticBackupFailed, let attempted = overview.lastAttemptedAutomaticBackup {
                (
                    .alertIcon,
                    .haErrorColor,
                    strings.summaryFailed,
                    strings.summaryFailedDescription(relative(attempted))
                )
            } else if let last {
                (
                    .checkIcon,
                    .haSuccessColor,
                    strings.summarySuccess,
                    strings.summaryLastSuccessful(relative(last.date), last.agents.filter(\.succeeded).count)
                )
            } else {
                (.alertIcon, .haWarningColor, strings.summaryNoBackup, strings.summaryNoBackupDescription)
            }
        VStack(alignment: .leading, spacing: 12) {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(heading)
                        .haFont(.headline)
                    Text(description)
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } icon: {
                MaterialDesignIconsImage(icon: icon, size: 24)
                    .foregroundStyle(color)
            }
            Label {
                Text(next)
                    .haFont(.subheadline)
            } icon: {
                MaterialDesignIconsImage(icon: .calendarSyncIcon, size: 24)
                    .haTextStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func relative(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        return formatter.localizedString(for: date, relativeTo: reference)
    }

    private var next: String {
        guard let next = overview.nextAutomaticBackup else {
            return strings.summaryNoAutomatic
        }
        var calendar = Calendar.current
        calendar.timeZone = presenter.timeZone
        let day = if calendar.isDate(next, inSameDayAs: reference) {
            strings.today
        } else if let tomorrow = calendar.date(byAdding: .day, value: 1, to: reference),
                  calendar.isDate(next, inSameDayAs: tomorrow) {
            strings.tomorrow
        } else {
            presenter.mediumDateText(next)
        }
        return strings.summaryNext(day, presenter.timeText(next))
    }
}

#Preview {
    List {
        DashboardBackupSummaryView(
            overview: BackupOverview(),
            presenter: DashboardPreviewFixtures.context.presenter
        )
    }
}
