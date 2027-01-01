import HADashboardUIKit
import SwiftUI

/// The automatic backups' settings in a few lines, with the way to change them
/// (`ha-backup-overview-settings`).
struct DashboardBackupSettingsSummarySection<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    private let settings: BackupSettings
    private let agents: [BackupAgent]

    init(host: Host, settings: BackupSettings, agents: [BackupAgent]) {
        self.host = host
        self.settings = settings
        self.agents = agents
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    var body: some View {
        Section(strings.automaticBackup) {
            row(.calendarSyncIcon, strings.settingsSchedule, schedule)
            row(
                .databaseIcon,
                strings.settingsData,
                settings.includeDatabase ? strings.dataSettingsHistory : strings.dataSettingsOnly
            )
            row(.uploadIcon, strings.settingsLocations, locations)
            NavigationLink(strings.configure) {
                DashboardBackupSettingsPage(host: host)
                    .modifier(host.surroundings())
            }
        }
    }

    private func row(_ icon: MaterialDesignIcons, _ title: String, _ description: String) -> some View {
        Label {
            DashboardBackupLabel(title, description)
        } icon: {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .haTextStyle(.secondary)
        }
    }

    /// When, and how many are kept.
    private var schedule: String {
        let time = DashboardBackupSchedule.time(settings.time, presenter: host.context.presenter)
        let when: String
        switch settings.recurrence {
        case .never, .unknown:
            return strings.scheduleNever
        case .daily:
            when = strings.scheduleDaily(time)
        case .customDays:
            let days = settings.days.compactMap { strings.shortWeekdays[$0.rawValue] }
                .formatted(.list(type: .and).locale(locale))
            when = strings.scheduleDays(days, time)
        }
        let kept = if let copies = settings.retention.copies {
            strings.keepBackups(copies)
        } else if let days = settings.retention.days {
            strings.keepDays(days)
        } else {
            strings.keepAll
        }
        return "\(when) \(kept)"
    }

    private var locations: String {
        let known = settings.agentIds.filter { id in agents.contains { $0.id == id } }
        let offSite = known.filter { !BackupAgent.isLocal($0) }
        if known.isEmpty {
            return strings.locationsNone
        }
        if offSite.isEmpty {
            return strings.locationsLocalOnly
        }
        if offSite.count == 1, let only = offSite.first {
            return strings.locationsOne(
                DashboardBackupSupport.name(of: only, among: agents, host: host, strings: strings)
            )
        }
        return strings.locationsMany(offSite.count)
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardBackupSettingsSummarySection(
                host: DashboardSystemPagesPreviewHost(),
                settings: BackupSettings(agentIds: ["backup.local"], recurrence: .daily),
                agents: SystemPagesBackupFixtures.agentList
            )
        }
    }
}
