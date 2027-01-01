import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Each of the backups' pages the snapshot tests draw, on the fixture host, once it has read
/// what it shows.
enum SystemPagesBackupSnapshotPage: String, CaseIterable {
    /// The overview: the last backup went well.
    case overview
    /// The overview while the manager makes a backup after one that failed.
    case overviewCreating = "overview-creating"
    /// Every backup.
    case backups
    /// The backups a link narrowed to the manual ones.
    case backupsManual = "backups-manual"
    /// A backup's details.
    case details
    /// The details of a backup that did not reach every location.
    case detailsFailed = "details-failed"
    /// A backup the server does not know.
    case detailsNotFound = "details-not-found"
    /// The automatic backups' settings.
    case settings
    /// Restoring: what is about to happen.
    case restore
    /// Restoring a backup whose key the system does not hold.
    case restoreKey = "restore-key"
    /// A manual backup: what it holds.
    case generateData = "generate-data"
    /// A manual backup: its name and where it is kept.
    case generateLocations = "generate-locations"
    /// The key a download asks for, refused.
    case downloadKey = "download-key"
    /// A location whose backups are encrypted.
    case location
    /// A location the server does not know.
    case locationNotFound = "location-not-found"
    /// The overview before the automatic backups are set up.
    case overviewNotSetUp = "overview-not-set-up"
    /// The overview while a location cannot be read.
    case overviewAgentError = "overview-agent-error"
    /// Setting up: what backups are for.
    case setupWelcome = "setup-welcome"
    /// Setting up: saving the encryption key.
    case setupKey = "setup-key"
    /// Setting up: the recommended settings or one's own.
    case setupChoice = "setup-choice"
    /// Setting up: when.
    case setupSchedule = "setup-schedule"
    /// Setting up: what.
    case setupData = "setup-data"
    /// Setting up: where.
    case setupLocations = "setup-locations"
    /// Handing the server a backup file.
    case upload
    /// A file that is not a backup.
    case uploadUnsupported = "upload-unsupported"
    /// Changing the key: saving the old one.
    case changeKeyCurrent = "change-key-current"
    /// Changing the key: the new one.
    case changeKeyNew = "change-key-new"
    /// Changing the key: done.
    case changeKeyDone = "change-key-done"
    /// Where the Supervisor's own backups go.
    case defaultLocation = "default-location"
    /// What is backed up before an app's update.
    case appUpdates = "app-updates"
    /// A location that keeps its own number of backups.
    case locationRetention = "location-retention"

    var size: CGSize {
        switch self {
        case .settings: CGSize(width: 402, height: 1900)
        case .overview: CGSize(width: 402, height: 1500)
        case .details, .detailsFailed, .generateData, .location, .locationRetention:
            CGSize(width: 402, height: 1000)
        default: PanelSnapshotRenderer.phone
        }
    }

    @MainActor
    func view() -> some View {
        let host = DashboardSystemPagesPreviewHost()
        switch self {
        case .overviewCreating:
            host.answers["backup/info"] = SystemPagesBackupFixtures.info.merging([
                "state": "create_backup",
                "last_completed_automatic_backup": "2026-01-01T00:00:00+00:00",
            ])
        case .overviewNotSetUp:
            host.answers["backup/config/info"] = SystemPagesBackupFixtures.configNotSetUp
        case .overviewAgentError:
            host.answers["backup/info"] = SystemPagesBackupFixtures.info.merging([
                "agent_errors": ["google_drive.home": "The token has expired"],
            ])
        case .locationRetention:
            host.answers["backup/config/info"] = ["config": [
                "agents": ["google_drive.home": ["protected": false, "retention": ["copies": 5]]],
                "automatic_backups_configured": true,
                "create_backup": ["agent_ids": ["backup.local"]],
            ]]
        case .detailsFailed:
            host.answers["backup/details"] = ["backup": SystemPagesBackupFixtures.failedBackup]
        case .detailsNotFound:
            host.answers["backup/details"] = .object(["backup": .null])
        default:
            break
        }
        return NavigationStack {
            page(host)
        }
        .environmentObject(host.context)
        .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
    }

    @MainActor
    @ViewBuilder
    private func page(_ host: DashboardSystemPagesPreviewHost) -> some View {
        let backup = SystemPagesBackupFixtures.automaticBackup
        switch self {
        case .overview, .overviewCreating, .overviewNotSetUp, .overviewAgentError:
            SystemPagesRouteView(route: .backupOverview, host: host)
        case .backups:
            SystemPagesRouteView(route: .backups(SystemPagesQuery()), host: host)
        case .backupsManual:
            SystemPagesRouteView(route: .backups(SystemPagesQuery("type=manual")), host: host)
        case .details, .detailsFailed, .detailsNotFound:
            SystemPagesRouteView(route: .backupDetails(id: "a1"), host: host)
        case .settings:
            SystemPagesRouteView(route: .backupSettings, host: host)
        case .setupWelcome:
            setup(host, .welcome)
        case .setupKey:
            setup(host, .key)
        case .setupChoice:
            setup(host, .setup)
        case .setupSchedule:
            setup(host, .schedule)
        case .setupData:
            setup(host, .data)
        case .setupLocations:
            setup(host, .locations)
        case .upload:
            DashboardBackupUploadView(host: host, hasSupervisor: true) {}
        case .uploadUnsupported:
            DashboardBackupUploadView(
                host: host,
                hasSupervisor: true,
                file: URL(fileURLWithPath: "/tmp/holiday.zip")
            ) {}
        case .changeKeyCurrent:
            changeKey(host, .current)
        case .changeKeyNew:
            changeKey(host, .new)
        case .changeKeyDone:
            changeKey(host, .done)
        case .defaultLocation:
            DashboardBackupDefaultLocationView(host: host)
        case .appUpdates:
            SystemPagesRouteView(route: .backupAppUpdates, host: host)
        case .location, .locationRetention:
            SystemPagesRouteView(route: .backupLocation(agentId: "google_drive.home"), host: host)
        case .locationNotFound:
            SystemPagesRouteView(route: .backupLocation(agentId: "hassio.gone"), host: host)
        case .restore:
            DashboardBackupRestoreView(
                host: host,
                backup: backup,
                selection: BackupRestoreSelection(homeAssistant: true),
                asksForKey: false
            )
        case .restoreKey:
            DashboardBackupRestoreView(
                host: host,
                backup: backup,
                selection: BackupRestoreSelection(homeAssistant: true),
                asksForKey: true
            )
        case .generateData:
            DashboardBackupGenerateView(
                host: host,
                agents: SystemPagesBackupFixtures.agentList,
                password: nil,
                hasSupervisor: true
            ) { _ in }
        case .generateLocations:
            DashboardBackupGenerateView(
                host: host,
                agents: SystemPagesBackupFixtures.agentList,
                password: nil,
                hasSupervisor: true,
                startsOnLocations: true
            ) { _ in }
        case .downloadKey:
            DashboardBackupDownloadKeyView(
                host: host,
                backupId: "a1",
                agentId: "backup.local",
                error: "Incorrect encryption key"
            )
        }
    }

    /// A step of the setup, with the fixture's key: a new one is another at every run.
    @MainActor
    private func setup(_ host: DashboardSystemPagesPreviewHost, _ step: BackupSetupStep) -> some View {
        DashboardBackupSetupView(
            host: host,
            settings: BackupSettings(value: SystemPagesBackupFixtures.config),
            agents: SystemPagesBackupFixtures.agentList,
            hasSupervisor: true,
            cloudStatus: nil,
            skipsWelcome: false,
            step: step
        ) {}
    }

    @MainActor
    private func changeKey(
        _ host: DashboardSystemPagesPreviewHost,
        _ step: DashboardBackupChangeKeyStep
    ) -> some View {
        DashboardBackupChangeKeyView(
            host: host,
            oldKey: "ABCD-EFGH-IJKL-MNOP-QRST-UVWX-YZ12",
            newKey: "2345-6789-ABCD-EFGH-IJKL-MNOP-QRST",
            step: step
        ) {}
    }
}
