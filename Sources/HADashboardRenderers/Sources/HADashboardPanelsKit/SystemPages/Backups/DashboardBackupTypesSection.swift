import HADashboardUIKit
import SwiftUI

/// How many backups there are of each type, each leading to its own (`ha-backup-overview-backups`).
struct DashboardBackupTypesSection<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    private let overview: BackupOverview
    private let hasSupervisor: Bool

    init(host: Host, overview: BackupOverview, hasSupervisor: Bool) {
        self.host = host
        self.overview = overview
        self.hasSupervisor = hasSupervisor
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    /// Automatic, app update (with a Supervisor), manual.
    private var types: [BackupType] {
        hasSupervisor ? [.automatic, .appUpdate, .manual] : [.automatic, .manual]
    }

    var body: some View {
        Section(strings.myBackups) {
            ForEach(types, id: \.self) { type in
                let counted = overview.summary(of: type, hasSupervisor: hasSupervisor)
                NavigationLink {
                    list("type=\(type.rawValue)")
                } label: {
                    Label {
                        DashboardBackupLabel(
                            title(counted.count, of: type),
                            strings.totalSize(DashboardBackupSupport.size(counted.size, locale: locale))
                        )
                    } icon: {
                        MaterialDesignIconsImage(icon: icon(of: type), size: 24)
                            .haTextStyle(.secondary)
                    }
                }
            }
            NavigationLink(strings.showAll) {
                list("type=all")
            }
        }
    }

    private func list(_ query: String) -> some View {
        DashboardBackupsListPage(host: host, query: SystemPagesQuery(query))
            .modifier(host.surroundings())
    }

    private func title(_ count: Int, of type: BackupType) -> String {
        switch type {
        case .automatic: strings.countAutomatic(count)
        case .appUpdate: strings.countAppUpdate(count)
        case .manual, .unknown: strings.countManual(count)
        }
    }

    private func icon(of type: BackupType) -> MaterialDesignIcons {
        switch type {
        case .automatic: .calendarSyncIcon
        case .appUpdate: .puzzleIcon
        case .manual, .unknown: .gestureTapIcon
        }
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardBackupTypesSection(
                host: DashboardSystemPagesPreviewHost(),
                overview: BackupOverview(),
                hasSupervisor: true
            )
        }
    }
}
