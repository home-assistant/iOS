import HADashboardPanelsKit
import Shared

extension DashboardStartupStrings {
    /// The words about the server's startup, in the app's languages.
    static var app: DashboardStartupStrings {
        var strings = DashboardStartupStrings()
        strings.phasePreparing = L10n.NativeHome.Startup.Phase.preparing
        strings.phaseSetup = L10n.NativeHome.Startup.Phase.setup
        strings.phaseWrapUp = L10n.NativeHome.Startup.Phase.wrapUp
        strings.phaseStarting = L10n.NativeHome.Startup.Phase.starting
        strings.phaseRunning = L10n.NativeHome.Startup.Phase.running
        strings.details = L10n.NativeHome.Startup.details
        strings.integrations = { L10n.NativeHome.Startup.integrations($0, $1) }
        strings.integrationsUnknown = L10n.NativeHome.Startup.integrationsUnknown
        strings.elapsed = { L10n.NativeHome.Startup.elapsed($0) }
        strings.active = L10n.NativeHome.Startup.active
        strings.seconds = { L10n.NativeHome.Startup.seconds($0) }
        strings.failed = L10n.NativeHome.Startup.failed
        strings.started = { L10n.NativeHome.Startup.started($0) }
        strings.startedWithIssues = { seconds, count in
            count == 1
                ? L10n.NativeHome.Startup.StartedWithIssues.one(seconds, count)
                : L10n.NativeHome.Startup.StartedWithIssues.other(seconds, count)
        }
        strings.slowest = L10n.NativeHome.Startup.slowest
        strings.openIntegrations = L10n.NativeHome.Startup.openIntegrations
        strings.starting = L10n.NativeHome.Startup.starting
        strings.startingSecondary = L10n.NativeHome.Startup.startingSecondary
        strings.noticeStarted = L10n.NativeHome.Startup.noticeStarted
        strings.noticeStartedWithIssues = { count in
            count == 1
                ? L10n.NativeHome.Startup.NoticeStartedWithIssues.one(count)
                : L10n.NativeHome.Startup.NoticeStartedWithIssues.other(count)
        }
        strings.noticeDetails = L10n.NativeHome.Startup.noticeDetails
        return strings
    }
}
