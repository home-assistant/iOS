import HADashboardUIKit
import SwiftUI

/// What is backed up before an app's update, leading to its page
/// (`ha-backup-overview-app-update-backup`).
struct DashboardBackupAppUpdateSection<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    /// `nil` when the server does not say.
    private let settings: SupervisorUpdateSettings?

    init(host: Host, settings: SupervisorUpdateSettings?) {
        self.host = host
        self.settings = settings
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    private var headline: String {
        guard let settings else {
            return strings.appUpdateLocalOnly
        }
        return settings.backsUpApps
            ? "\(strings.updateBackUp) \(strings.keepBackups(settings.appBackupCopies))"
            : strings.updateSkip
    }

    var body: some View {
        Section {
            NavigationLink {
                DashboardBackupAppUpdatesPage(host: host)
                    .modifier(host.surroundings())
            } label: {
                Label {
                    Text(headline)
                } icon: {
                    MaterialDesignIconsImage(icon: .puzzleIcon, size: 24)
                        .haTextStyle(.secondary)
                }
            }
        } header: {
            Text(strings.appUpdateBackup)
        } footer: {
            Text(strings.appUpdateBackupDescription)
        }
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardBackupAppUpdateSection(
                host: DashboardSystemPagesPreviewHost(),
                settings: SupervisorUpdateSettings(backsUpApps: true, appBackupCopies: 2)
            )
        }
    }
}
